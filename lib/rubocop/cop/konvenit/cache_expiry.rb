module RuboCop
  module Cop
    module Konvenit
      # Every `Rails.cache` entry needs an expiry. Options passed as a variable or `**options` are accepted.
      class CacheExpiry < Base
        MSG = "Set `expires_in`: an entry without an expiry outlives the reason it was correct.".freeze
        RESTRICT_ON_SEND = %i[fetch write].freeze
        REQUIRED_ARGUMENTS = { fetch: 1, write: 2 }.freeze
        EXPIRY_OPTIONS = %i[expires_in expires_at].freeze

        # @!method rails_cache?(node)
        def_node_matcher :rails_cache?, "(send (send (const {nil? cbase} :Rails) :cache) ...)"

        def on_send(node)
          return unless rails_cache?(node) && stores?(node)

          add_offense(node) unless expiry?(node)
        end

        private

        def stores?(node)
          node.method?(:write) || node.block_literal? || node.block_argument?
        end

        def expiry?(node)
          arguments = node.arguments.reject(&:block_pass_type?)
          options = arguments[REQUIRED_ARGUMENTS.fetch(node.method_name)]
          return false unless options
          return true unless options.hash_type?

          options.children.any? do |option|
            option.kwsplat_type? || (option.key.sym_type? && EXPIRY_OPTIONS.include?(option.key.value))
          end
        end
      end
    end
  end
end
