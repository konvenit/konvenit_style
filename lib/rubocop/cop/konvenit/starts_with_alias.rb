module RuboCop
  module Cop
    module Konvenit
      # Ruby's own `start_with?`/`end_with?` over the ActiveSupport aliases.
      class StartsWithAlias < Base
        extend AutoCorrector

        MSG = "Use `%<preferred>s` instead of the ActiveSupport alias `%<alias>s`.".freeze
        PREFERRED = { starts_with?: :start_with?, ends_with?: :end_with? }.freeze
        RESTRICT_ON_SEND = PREFERRED.keys.freeze

        def on_send(node)
          preferred = PREFERRED.fetch(node.method_name)
          message = format(MSG, preferred: preferred, alias: node.method_name)
          add_offense(node.loc.selector, message: message) do |corrector|
            corrector.replace(node.loc.selector, preferred.to_s)
          end
        end
        alias on_csend on_send
      end
    end
  end
end
