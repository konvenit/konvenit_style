module RuboCop
  module Cop
    module Konvenit
      # A controller with actions has to call one of the `AuthorizingMethods`; `web_access` only authenticates.
      # Checks direct children of `ApplicationController`: any other parent may authorize for them.
      class UnauthorizedController < Base
        MSG = "Authorize every action with `authorize!` or `authorize_resource`.".freeze

        # @!method application_controller?(node)
        def_node_matcher :application_controller?, "(const {nil? cbase} :ApplicationController)"

        def on_class(node)
          return unless application_controller?(node.parent_class)
          return if authorizes?(node) || public_actions(node).empty?

          add_offense(node.identifier)
        end

        private

        def authorizes?(node)
          node.each_descendant(:send).any? { |call| authorizing_methods.include?(call.method_name.to_s) }
        end

        def public_actions(node)
          return [] unless node.body

          statements = node.body.begin_type? ? node.body.children : [node.body]
          statements.take_while { |statement| !private_section?(statement) }.select(&:def_type?)
        end

        def private_section?(statement)
          statement.send_type? && statement.bare_access_modifier? && !statement.method?(:public)
        end

        def authorizing_methods
          cop_config.fetch("AuthorizingMethods", [])
        end
      end
    end
  end
end
