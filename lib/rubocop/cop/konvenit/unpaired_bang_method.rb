module RuboCop
  module Cop
    module Konvenit
      # A `!` marks the dangerous twin of a method, so a bang method needs its non-bang counterpart in the
      # same class. `AllowedMethods` lists framework methods that are overridden, such as `save!`.
      class UnpairedBangMethod < Base
        MSG = "Define `%<counterpart>s` as well, or drop the `!`: a bang marks the dangerous twin of a method.".freeze

        def on_def(node)
          check(node, :def)
        end

        def on_defs(node)
          check(node, :defs)
        end

        private

        def check(node, type)
          return unless node.method_name.end_with?("!")
          return if allowed_methods.include?(node.method_name.to_s)

          counterpart = node.method_name.to_s.delete_suffix("!").to_sym
          return if sibling_methods(node, type).include?(counterpart)

          add_offense(node.loc.name, message: format(MSG, counterpart: counterpart))
        end

        def sibling_methods(node, type)
          scope = node.each_ancestor(:class, :module, :sclass).first
          body = scope ? scope.body : processed_source.ast
          statements = body&.begin_type? ? body.children : [body]
          statements.select { |statement| statement.respond_to?(:type) && statement.type == type }
                    .map(&:method_name)
        end

        def allowed_methods
          cop_config.fetch("AllowedMethods", [])
        end
      end
    end
  end
end
