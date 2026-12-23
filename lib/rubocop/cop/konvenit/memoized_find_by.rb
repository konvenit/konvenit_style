module RuboCop
  module Cop
    module Konvenit
      # `@x ||= find_by(...)` runs the query again on every call while the record does not exist.
      # `find_by_sql` returns an array, which `||=` memoizes fine.
      class MemoizedFindBy < Base
        MSG = "Memoize `find_by` with `defined?`: `||=` queries again whenever it found nothing.".freeze
        FINDER = /\Afind_by(?:_(?!sql\z)\w+)?\z/

        # @!method memoized_call(node)
        def_node_matcher :memoized_call, "(or_asgn (ivasgn _) $(call _ _ ...))"

        def on_or_asgn(node)
          call = memoized_call(node)
          add_offense(node) if call && call.method_name.to_s.match?(FINDER)
        end
      end
    end
  end
end
