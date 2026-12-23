module RuboCop
  module Cop
    module Konvenit
      # `sleep` blocks a worker thread in a job and makes a spec slow and flaky.
      class Sleep < Base
        MSG = "Don't `sleep`: Capybara matchers wait on their own, and a job re-enqueues itself with a delay.".freeze
        RESTRICT_ON_SEND = %i[sleep].freeze

        # @!method kernel_sleep?(node)
        def_node_matcher :kernel_sleep?, "(send {nil? (const {nil? cbase} :Kernel)} :sleep ...)"

        def on_send(node)
          add_offense(node) if kernel_sleep?(node)
        end
      end
    end
  end
end
