module RuboCop
  module Cop
    module Konvenit
      # Ticket context belongs in commits, branches and pull requests. `Pattern` matches a ticket number.
      class TicketReferenceComment < Base
        MSG = "Put ticket numbers in commits, branches and pull requests, not in comments.".freeze

        def on_new_investigation
          processed_source.comments.each do |comment|
            add_offense(comment) if comment.text.match?(pattern)
          end
        end

        private

        def pattern
          Regexp.new(cop_config.fetch("Pattern", "\\bMP-\\d+\\b"))
        end
      end
    end
  end
end
