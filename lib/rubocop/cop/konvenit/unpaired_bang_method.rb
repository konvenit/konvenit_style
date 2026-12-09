module RuboCop
  module Cop
    module Konvenit
      # A `!` marks the dangerous twin of a method, so a bang method needs its non-bang counterpart in the
      # same class. `AllowedMethods` lists framework methods that are overridden, such as `save!`.
      class UnpairedBangMethod < Base
        MSG = "Define `%<counterpart>s` as well, or drop the `!`: a bang marks the dangerous twin of a method.".freeze
        BANG_METHOD = /\A\w+!\z/

        def on_def(node)
          name = node.method_name.to_s
          return unless name.match?(BANG_METHOD)
          return if allowed_methods.include?(name)

          counterpart = name.delete_suffix("!").to_sym
          return if sibling_methods(node).include?(counterpart)

          add_offense(node.loc.name, message: format(MSG, counterpart: counterpart))
        end
        alias on_defs on_def

        private

        # Methods of the same class and kind (instance or class method) as `node`, wherever they sit in it.
        def sibling_methods(node)
          scope = owner(node)
          methods = (scope || processed_source.ast).each_node(:def, :defs)
          methods.select { |other| owner(other) == scope && class_method?(other) == class_method?(node) }
                 .map(&:method_name)
        end

        def owner(node)
          node.each_ancestor(:class, :module).first
        end

        def class_method?(node)
          node.defs_type? || node.each_ancestor(:sclass, :class, :module).first&.sclass_type? || false
        end

        def allowed_methods
          cop_config.fetch("AllowedMethods", [])
        end
      end
    end
  end
end
