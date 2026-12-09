module RuboCop
  module Cop
    module Konvenit
      # Stubbing `Time` or `Date` misses every other way the code reads the clock; travel the clock instead.
      class TimeStub < Base
        MSG = "Freeze or travel the clock (`freeze_time`, `travel_to` or Timecop) " \
              "instead of stubbing `%<clock>s`.".freeze
        RESTRICT_ON_SEND = %i[allow expect stub].freeze
        CLOCKS = %i[Time Date DateTime].freeze

        # @!method stubbed_clock(node)
        def_node_matcher :stubbed_clock, <<~PATTERN
          {
            (send nil? {:allow :expect} (const {nil? cbase} $_))
            (send (const {nil? cbase} $_) :stub ...)
          }
        PATTERN

        def on_send(node)
          clock = stubbed_clock(node)
          return unless CLOCKS.include?(clock)
          return if node.method?(:expect) && !message_expectation?(node)

          add_offense(node, message: format(MSG, clock: clock))
        end

        private

        # `expect(Time).to receive(:now).and_return(noon)`: the matcher chain starts with `receive`.
        def message_expectation?(node)
          parent = node.parent
          return false unless parent&.send_type?

          matcher = parent.first_argument
          matcher = matcher.receiver while matcher&.send_type? && matcher.receiver
          matcher&.send_type? && matcher.method_name.to_s.start_with?("receive")
        end
      end
    end
  end
end
