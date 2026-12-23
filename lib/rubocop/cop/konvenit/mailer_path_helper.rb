module RuboCop
  module Cop
    module Konvenit
      # Links in a mail need the host, so mailers use `_url` helpers. Methods the mailer defines itself are
      # accepted. `AllowedMethods` lists methods that end in `_path` but build no link.
      class MailerPathHelper < Base
        MSG = "Use `%<url_helper>s`: a mail has no host to resolve a relative path.".freeze

        def on_send(node)
          name = node.method_name.to_s
          return unless name.end_with?("_path") && route_receiver?(node.receiver)
          return if cop_config.fetch("AllowedMethods", []).include?(name) || defined_here?(node)

          add_offense(node.loc.selector, message: format(MSG, url_helper: "#{name.delete_suffix('_path')}_url"))
        end

        private

        def route_receiver?(receiver)
          receiver.nil? || (receiver.send_type? && receiver.method?(:url_helpers))
        end

        def defined_here?(node)
          processed_source.ast.each_node(:def).any? { |method| method.method?(node.method_name) }
        end
      end
    end
  end
end
