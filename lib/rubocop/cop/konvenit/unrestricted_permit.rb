module RuboCop
  module Cop
    module Konvenit
      # Strong parameters only protect the keys they name: `permit!` and `key: {}` name none.
      class UnrestrictedPermit < Base
        MSG_PERMIT_ALL = "Permit each attribute by name: `permit!` accepts every key.".freeze
        MSG_OPEN_HASH = "Permit the nested keys by name: an open hash accepts every key.".freeze
        RESTRICT_ON_SEND = %i[permit permit!].freeze

        def on_send(node)
          if node.method?(:permit!)
            add_offense(node.loc.selector, message: MSG_PERMIT_ALL)
          else
            open_hash_pairs(node).each { |pair| add_offense(pair, message: MSG_OPEN_HASH) }
          end
        end
        alias on_csend on_send

        private

        def open_hash_pairs(node)
          node.arguments.flat_map { |argument| argument.each_node(:pair).to_a }
              .select { |pair| pair.value.hash_type? && pair.value.pairs.empty? }
        end
      end
    end
  end
end
