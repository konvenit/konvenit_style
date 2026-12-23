module RuboCop
  module Cop
    module Konvenit
      # `params`, the referer and URLs stored in the session are attacker-controlled redirect targets.
      # A target passed through another method is accepted: the cop cannot see whether that method checks it.
      class UnsafeRedirect < Base
        MSG = "Wrap the target in `url_from`: a redirect to user input can leave our site.".freeze
        RESTRICT_ON_SEND = %i[redirect_to].freeze
        CONVERSIONS = %i[presence to_s].freeze

        # @!method user_input?(node)
        def_node_matcher :user_input?, <<~PATTERN
          {
            (call (send nil? {:params :session}) {:[] :fetch :dig :delete} ...)
            (call (send nil? :request) {:referer :referrer})
          }
        PATTERN

        def on_send(node)
          target = node.first_argument
          possible_targets(target).select { |value| user_input?(value) }.each { |value| add_offense(value) } if target
        end

        private

        def possible_targets(node)
          case node&.type
          when :or then node.children.flat_map { |child| possible_targets(child) }
          when :if then node.branches.flat_map { |branch| possible_targets(branch) }
          when :begin, :dstr then possible_targets(node.children.first)
          when :send, :csend then CONVERSIONS.include?(node.method_name) ? possible_targets(node.receiver) : [node]
          else []
          end
        end
      end
    end
  end
end
