module Shiplico
  module Rails
    # Checks a message of Shiplico, then gives it to the listeners.
    class WebhooksController < ActionController::API
      def create
        event = Webhook.construct_event(request.raw_post, request.env, Rails.webhook_secret)
      rescue SignatureVerificationError => error
        render plain: error.message, status: :unauthorized
      else
        Rails.dispatch(event)
        head :no_content
      end
    end
  end
end
