# Shiplico for Ruby on Rails

[![CI](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml/badge.svg)](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/Shiplico/shiplico-rails)](LICENSE)

This engine gives the client of the [Shiplico Ruby SDK](https://github.com/Shiplico/shiplico-sdk-ruby) to a Rails application. It also receives the webhooks of Shiplico and calls your code.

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

