module RuboCop
  module Cop
    module Konvenit
      # A condition in an `it` description belongs in a `context`, so the spec output reads as a scenario.
      class ConditionalExampleDescription < Base
        MSG = 'Move the condition into a `context "when ..."` block.'.freeze
        RESTRICT_ON_SEND = %i[it specify example scenario].freeze
        CONDITIONAL = /\b(if|when|unless)\b/

        def on_send(node)
          description = node.first_argument
          return unless node.receiver.nil? && description&.type?(:str, :dstr)

          add_offense(description) if description.source.match?(CONDITIONAL)
        end
      end
    end
  end
end
