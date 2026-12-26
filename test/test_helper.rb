ENV["RAILS_ENV"] = "test"

require "minitest/autorun"
require "webmock/minitest"
require "logger"
require "rails"
require "active_support/test_case"

require "shiplico-rails"

SECRET = "whsec_MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw"

class ShopApplication < Rails::Application
  config.root = __dir__
  config.eager_load = true
  config.logger = Logger.new(nil)
  config.secret_key_base = "test"
  config.hosts.clear
  config.cache_store = :memory_store
  config.action_dispatch.show_exceptions = :all
  config.consider_all_requests_local = false
  config.shiplico.api_key = "shiplico_test"
  config.shiplico.webhook_secret = SECRET
  config.shiplico.locale = "fr"
end

ShopApplication.initialize!
ShopApplication.routes.draw { mount Shiplico::Rails::Engine => "/shiplico" }
