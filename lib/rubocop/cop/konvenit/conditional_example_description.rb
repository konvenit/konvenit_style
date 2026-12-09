module RuboCop
  module Cop
    module Konvenit
      # A condition in an `it` description belongs in a `context`, so the spec output reads as a scenario.
      class ConditionalExampleDescription < Base
        MSG = 'Move the condition into a `context "when ..."` block.'.freeze
        include ExampleDescription

        RESTRICT_ON_SEND = EXAMPLE_METHODS
        CONDITIONAL = /\b(?:if|when|unless)\b/

        def on_send(node)
          description = example_description(node)
          add_offense(description) if description&.source&.match?(CONDITIONAL)
        end
      end
    end
  end
end
