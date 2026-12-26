# Shiplico for Ruby on Rails

[![CI](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml/badge.svg)](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/Shiplico/shiplico-rails)](LICENSE)

This engine gives the client of the [Shiplico Ruby SDK](https://github.com/Shiplico/shiplico-sdk-ruby) to a Rails application. It covers the two parts of a delivery:

- **At the checkout**: your buyers see the carriers of the shop, with the delay and the price for their address.
- **After the payment**: Shiplico gets the order, checks the address and makes the label.

The engine also receives the webhooks of Shiplico and calls your code.

The API cannot create a label: a person confirms each batch in Shiplico.

## Requirements

- Rails 7.2 or later
- Ruby 3.2 or later
- A Shiplico plan that includes the API: Pro, Business or Scale

## Installation

```bash
bundle add shiplico-rails
```

Create a key under **API keys** in Shiplico. Keep it on your server: it opens the whole shop. Put it in the variable `SHIPLICO_KEY`, or read it from the credentials in `config/application.rb`:

```ruby
config.shiplico.api_key = credentials.dig(:shiplico, :api_key)
config.shiplico.webhook_secret = credentials.dig(:shiplico, :webhook_secret)
config.shiplico.locale = "fr" # the language of the problems of an order
```

## Calls to the API

```ruby
Shiplico::Rails.client.orders.upsert("1001", reference: "CMD-1001")
```

The [SDK](https://github.com/Shiplico/shiplico-sdk-ruby) describes each call.

### Checkout

The merchant chooses the delivery modes, their countries and their prices under **Delivery modes** in Shiplico. Your checkout shows the ones that go to the buyer. The weight is in grams, and the amounts are in cents.

```ruby
class DeliveriesController < ApplicationController
  def index
    offers = Shiplico::Rails.delivery_modes.filter_map do |mode|
      price = mode.price_for(country: cart.country, postal_code: cart.postal_code, weight: cart.weight, goods: cart.amount)
      { name: mode.name, carrier: mode.carrier_name, delay: mode.description, price: } if price
    end
    render json: offers
  end
end
```

`price_for` gives `nil` when the mode does not go to the country, or when the cart is too heavy. The price is 0 when the goods reach the amount of the free delivery. Show only the modes in the currency of the cart. The price does not include the customs duties of the destination country.

The cache of Rails keeps a copy for one day, so the checkout does not wait for the API. When the API does not answer, the checkout keeps the old modes. The engine reads the modes again when the [webhook](#webhooks) `delivery_modes.updated` arrives.

When the buyer pays, send the `name` of the mode in the field `delivery_mode:` of the order: Shiplico then knows the carrier and the service of the label.

### Pickup points

When the buyer chose a service with a pickup point, your page can show the points near their address. The weight is in grams.

```ruby
class PickupPointsController < ApplicationController
  def index
    points = Shiplico::Rails.client.pickup_points.list(
      delivery_mode: "Pickup point",
      country: "FR",
      postal_code: params.expect(:postal_code),
      weight: 1600
    )
    render json: points.map(&:to_h)
  end
end
```

Save the choice of the buyer, then send its `id` and its `network` in the fields `pickup_point:` and `pickup_network:` of the order. The delivery mode is the one of your shop. A delivery rule in Shiplico must link it to a service with a pickup point.

## Webhooks

1. Mount the engine in `config/routes.rb`:

    ```ruby
    mount Shiplico::Rails::Engine => "/shiplico"
    ```

2. In Shiplico, open **Webhooks** and add the address `https://<your application>/shiplico/webhook`. Copy the secret into `SHIPLICO_WEBHOOK_SECRET`. Without the secret, every message is refused.

3. Listen to a type of message in `config/initializers/shiplico.rb`:

    ```ruby
    Shiplico::Rails.on "label.created" do |event|
      SaveTrackingNumberJob.perform_later(event.data["order"]["id"], event.data["trackingNumber"])
    end
    ```

The types are `label.created`, `label.refused`, `label.cancelled`, `return.created`, `batch.completed`, `delivery_modes.updated` and `ping`. Without a type, `on` listens to all of them.

Shiplico waits 5 seconds for the answer, so put long work in a queue. When a listener fails, the answer is an error and Shiplico sends the message again, for almost six hours. After a success, the cache of Rails remembers the message for one day, and a repeat is ignored. Two servers must share this memory.

When `simulated` is `true` in the data, the label is a specimen: do not send its number to the buyer.

## Development

```bash
bundle install
bundle exec rake test
bundle exec rubocop
```

### Release

The commits follow [Conventional Commits](https://www.conventionalcommits.org/). To publish a version, merge `main` into `stable`:

```bash
git switch stable
git merge main
git push
```

GitHub runs the tests, chooses the number from the commits, writes the changelog and creates the release. It also publishes the gem on RubyGems.

## License

The gem is available under the [MIT License](LICENSE).
