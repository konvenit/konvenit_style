module RuboCop
  module Cop
    module Konvenit
      # Controller specs test the framework more than the behaviour. The offense sits on the first line, so
      # reviewdog's added-lines filter reports it for new controller specs only.
      class ControllerSpec < Base
        MSG = "Cover the flow with a request or feature spec instead of a new controller spec.".freeze
        CONTROLLER_SPEC = %r{(?:\A|/)spec/controllers/}

        def on_new_investigation
          return unless processed_source.file_path.to_s.match?(CONTROLLER_SPEC)
          return if processed_source.lines.empty?

          add_offense(processed_source.buffer.line_range(1))
        end
      end
    end
  end
end
