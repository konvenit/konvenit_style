module RuboCop
  module Cop
    module Konvenit
      # Mail goes out through a job, so a slow mail server never holds up a request.
      class DeliverNow < Base
        MSG = "Use `deliver_later`: `deliver_now` blocks the request until the mail is sent.".freeze
        RESTRICT_ON_SEND = %i[deliver_now deliver_now!].freeze

        def on_send(node)
          add_offense(node.loc.selector)
        end
        alias on_csend on_send
      end
    end
  end
end
