module RuboCop
  module Cop
    module Konvenit
      # konvenit's `to_bool` raises on an unknown value; `Boolean.new.cast("flase")` returns `true`.
      class BooleanCast < Base
        MSG = "Use `to_bool`: it raises on a value it does not recognise, where `cast` returns `true`.".freeze
        RESTRICT_ON_SEND = %i[cast].freeze

        # @!method boolean_cast?(node)
        def_node_matcher :boolean_cast?, <<~PATTERN
          (send (send (const (const (const {nil? cbase} {:ActiveRecord :ActiveModel}) :Type) :Boolean) :new) :cast _)
        PATTERN

        def on_send(node)
          add_offense(node) if boolean_cast?(node)
        end
      end
    end
  end
end
