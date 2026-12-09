module RuboCop
  module Cop
    module Konvenit
      # Stubbing `Time` or `Date` misses every other way the code reads the clock; travel the clock instead.
      class TimeStub < Base
        MSG = "Freeze or travel the clock (`freeze_time`, `travel_to` or Timecop) instead of stubbing `%<clock>s`.".freeze
        RESTRICT_ON_SEND = %i[allow expect stub].freeze
        CLOCKS = %w[Time Date DateTime].freeze

        # @!method stubbed_clock(node)
        def_node_matcher :stubbed_clock, <<~PATTERN
          {
            (send nil? {:allow :expect} (const {nil? cbase} $_))
            (send (const {nil? cbase} $_) :stub ...)
          }
        PATTERN

        def on_send(node)
          clock = stubbed_clock(node)&.to_s
          return unless CLOCKS.include?(clock)
          return if node.method?(:expect) && !message_expectation?(node)

          add_offense(node, message: format(MSG, clock: clock))
        end

        private

        def message_expectation?(node)
          matcher = node.parent&.first_argument
          node.parent&.send_type? && matcher&.send_type? && matcher.method_name.to_s.start_with?("receive")
        end
      end
    end
  end
end
