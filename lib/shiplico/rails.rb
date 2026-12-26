require "shiplico"

require_relative "rails/version"
require_relative "rails/engine"

module Shiplico
  module Rails
    # Shiplico sends a message again for almost six hours.
    MEMORY = 86_400
    private_constant :MEMORY

    @listeners = []
    @mutex = Mutex.new

    class << self
      # The client of the shop. The whole process shares it.
      def client
        @mutex.synchronize do
          @client ||= Client.new(config.api_key || ENV["SHIPLICO_KEY"], locale: config.locale)
        end
      end

      # Calls the block when Shiplico sends a message of this type. Without a type, it gets all the messages.
      #
      # @yieldparam event [Shiplico::WebhookEvent]
      def on(type = nil, &block)
        raise ArgumentError, "Give a block." unless block

        @listeners << [ type&.to_s, block ]
        nil
      end

      # Gives a message to the listeners, once.
      #
      # @api private
      def dispatch(event)
        key = "shiplico:webhook:#{event.id}"
        return if ::Rails.cache.exist?(key)

        @listeners.each { |type, block| block.call(event) if type.nil? || type == event.type }
        # After the listeners: when one of them fails, the next attempt must reach it.
        ::Rails.cache.write(key, true, expires_in: MEMORY)
      end

      # Forgets the client and the listeners, for the tests.
      def reset!
        @mutex.synchronize { @client = nil }
        @listeners.clear
      end

      def webhook_secret = config.webhook_secret || ENV["SHIPLICO_WEBHOOK_SECRET"]

      private

      def config = ::Rails.application.config.shiplico
    end
  end
end
