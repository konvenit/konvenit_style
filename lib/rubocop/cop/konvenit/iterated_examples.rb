module RuboCop
  module Cop
    module Konvenit
      # Examples generated in a loop hide what each one checks and fail with unreadable names.
      class IteratedExamples < Base
        MSG = "Write each example out instead of generating it in a loop.".freeze
        ITERATORS = %i[each each_with_index each_pair each_with_object].freeze
        EXAMPLE_METHODS = %i[
          it specify example scenario context describe feature
          it_behaves_like it_should_behave_like include_examples
        ].freeze

        def on_block(node)
          return unless ITERATORS.include?(node.method_name)
          return unless statements(node.body).any? { |statement| example?(statement) }

          add_offense(node.send_node)
        end
        alias on_numblock on_block

        private

        def statements(body)
          return [] if body.nil?

          body.begin_type? ? body.children : [body]
        end

        def example?(statement)
          call = statement.block_type? ? statement.send_node : statement
          call.send_type? && call.receiver.nil? && EXAMPLE_METHODS.include?(call.method_name)
        end
      end
    end
  end
end
