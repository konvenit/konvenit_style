module RuboCop
  module Cop
    module Konvenit
      # A regex used twice in a file belongs in a constant, so its name explains it and it changes in one place.
      # Interpolated regexes are ignored: the same source can match something else.
      class RepeatedRegexp < Base
        MSG = "Extract the repeated regex to a constant.".freeze

        def on_new_investigation
          return unless processed_source.ast

          regexps = processed_source.ast.each_node(:regexp).reject(&:interpolation?)
          regexps.group_by { |regexp| [regexp.content, regexp.regopt] }.each_value do |same|
            repetitions(same).each { |regexp| add_offense(regexp) }
          end
        end

        private

        def repetitions(regexps)
          constants, literals = regexps.partition { |regexp| regexp.each_ancestor(:casgn).any? }
          constants.any? ? literals : literals.drop(1)
        end
      end
    end
  end
end
