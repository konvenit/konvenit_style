module RuboCop
  module Cop
    module Konvenit
      # A TODO, FIXME or HACK note in a comment is a ticket nobody can find or prioritise.
      class TodoComment < Base
        MSG = "Track TODO, FIXME and HACK notes as tickets, not in comments.".freeze
        KEYWORD = /\b(TODO|FIXME|HACK)\b/

        def on_new_investigation
          processed_source.comments.each do |comment|
            add_offense(comment) if comment.text.match?(KEYWORD)
          end
        end
      end
    end
  end
end
