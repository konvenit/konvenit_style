module RuboCop
  module Cop
    module Konvenit
      # A controller helper method is a presenter waiting to happen. `AllowedMethods` lists the
      # `current_user`-style accessors that stay.
      class HelperMethod < Base
        MSG = "Move `%<name>s` into a presenter instead of a controller helper method.".freeze
        RESTRICT_ON_SEND = %i[helper_method].freeze

        def on_send(node)
          return unless node.receiver.nil?

          node.arguments.select(&:sym_type?).each do |argument|
            next if allowed_methods.include?(argument.value.to_s)

            add_offense(argument, message: format(MSG, name: argument.value))
          end
        end

        private

        def allowed_methods
          cop_config.fetch("AllowedMethods", [])
        end
      end
    end
  end
end
