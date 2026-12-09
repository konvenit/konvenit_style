module RuboCop
  module Cop
    module Konvenit
      # Specs build records through factories. `AllowedReceivers` lists constants whose `create` is no model.
      class ModelCreateInSpec < Base
        MSG = "Build test data with a factory: `create(:model)` instead of `Model.create`.".freeze
        RESTRICT_ON_SEND = %i[create create!].freeze

        def on_send(node)
          receiver = node.receiver
          return unless receiver&.const_type?
          return if allowed_receivers.include?(receiver.const_name)

          add_offense(node)
        end

        private

        def allowed_receivers
          cop_config.fetch("AllowedReceivers", [])
        end
      end
    end
  end
end
