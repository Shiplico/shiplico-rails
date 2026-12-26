# Shiplico for Ruby on Rails

[![CI](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml/badge.svg)](https://github.com/Shiplico/shiplico-rails/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/Shiplico/shiplico-rails)](LICENSE)

This engine gives the client of the [Shiplico Ruby SDK](https://github.com/Shiplico/shiplico-sdk-ruby) to a Rails application. It also receives the webhooks of Shiplico and calls your code.

The API cannot create a label: a person confirms each batch in Shiplico.

## Requirements

- Rails 7.2 or later
- Ruby 3.2 or later
- A Shiplico plan that includes the API: Pro, Business or Scale

