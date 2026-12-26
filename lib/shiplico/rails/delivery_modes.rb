module Shiplico
  module Rails
    # Keeps a copy of the delivery modes in the cache of Rails, so the checkout does not wait for the API.
    #
    # @api private
    module DeliveryModes
      KEY = "shiplico:delivery-modes"
      MAX_AGE = 86_400
      RETRY_DELAY = 300
      private_constant :KEY, :MAX_AGE, :RETRY_DELAY

      class << self
        def list
          copy = ::Rails.cache.read(KEY)
          return build(copy[:modes]) if copy && Time.now.to_i < copy[:expires_at]

          begin
            refresh
          rescue Shiplico::Error
            raise if copy.nil?

            save(copy[:modes], RETRY_DELAY)
            build(copy[:modes])
          end
        end

        def refresh
          modes = Rails.client.delivery_modes.list
          save(modes.map { |mode| { **mode.to_h, prices: mode.prices.map(&:to_h) } }, MAX_AGE)
          modes
        end

        private

        def save(modes, age)
          ::Rails.cache.write(KEY, { modes:, expires_at: Time.now.to_i + age })
        end

        def build(modes)
          modes.map { |mode| DeliveryMode.new(**mode, prices: mode[:prices].map { |price| DeliveryPrice.new(**price) }) }
        end
      end
    end
  end
end
