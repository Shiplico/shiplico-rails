require "shiplico"

require_relative "rails/version"
require_relative "rails/engine"

module Shiplico
  module Rails
    @mutex = Mutex.new

    class << self
      # The client of the shop. The whole process shares it.
      def client
        @mutex.synchronize do
          @client ||= Client.new(config.api_key || ENV["SHIPLICO_KEY"], locale: config.locale)
        end
      end

      # Forgets the client, for the tests.
      def reset!
        @mutex.synchronize { @client = nil }
      end

      private

      def config = ::Rails.application.config.shiplico
    end
  end
end
