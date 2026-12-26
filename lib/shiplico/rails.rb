require "shiplico"

require_relative "rails/version"
require_relative "rails/engine"

module Shiplico
  module Rails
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

      # Forgets the client and the listeners, for the tests.
      def reset!
        @mutex.synchronize { @client = nil }
        @listeners.clear
      end

      private

      def config = ::Rails.application.config.shiplico
    end
  end
end
