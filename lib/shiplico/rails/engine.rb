require "rails/engine"
require "action_controller/railtie"

module Shiplico
  module Rails
    class Engine < ::Rails::Engine
      isolate_namespace Shiplico::Rails

      config.shiplico = ActiveSupport::OrderedOptions.new
    end
  end
end
