module RuboCop
  module Cop
    module Konvenit
      # Keeps `it` descriptions short enough to read in the spec output. `Max` is the longest allowed.
      class ExampleDescriptionLength < Base
        MSG = "Example description is too long. [%<length>d/%<max>d]".freeze
        RESTRICT_ON_SEND = %i[it specify example scenario].freeze

        def on_send(node)
          description = node.first_argument
          return unless node.receiver.nil? && description&.type?(:str, :dstr)

          length = description_text(description).length
          return if length <= max

          add_offense(description, message: format(MSG, length: length, max: max))
        end

        private

        def description_text(description)
          description.str_type? ? description.value : description.source[1...-1]
        end

        def max
          cop_config.fetch("Max", 60)
        end
      end
    end
  end
end
