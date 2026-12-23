module RuboCop
  module Cop
    module Konvenit
      # Finds the literal description of an `it`-style example, for the cops that check it.
      module ExampleDescription
        EXAMPLE_METHODS = %i[it specify example scenario].freeze

        private

        def example_description(node)
          description = node.first_argument
          description if node.receiver.nil? && description&.type?(:str, :dstr)
        end
      end
    end
  end
end
