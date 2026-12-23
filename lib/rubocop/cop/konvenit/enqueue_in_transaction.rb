module RuboCop
  module Cop
    module Konvenit
      # A job enqueued inside a transaction can start before the commit and read stale or missing data.
      # Only sees a transaction in the same method, not one opened by a caller.
      class EnqueueInTransaction < Base
        MSG = "Enqueue after the transaction: the job can start before the commit.".freeze
        RESTRICT_ON_SEND = %i[deliver_later deliver_later! perform_async perform_at perform_in perform_later].freeze
        TRANSACTION_METHODS = %i[transaction with_lock].freeze
        COMMIT_METHODS = %i[after_commit after_all_transactions_commit].freeze

        def on_send(node)
          boundary = node.each_ancestor(:any_block).map(&:method_name)
                         .find { |name| (TRANSACTION_METHODS + COMMIT_METHODS).include?(name) }

          add_offense(node.loc.selector) if TRANSACTION_METHODS.include?(boundary)
        end
        alias on_csend on_send
      end
    end
  end
end
