require_relative "lib/shiplico/rails/version"

Gem::Specification.new do |spec|
  spec.name = "shiplico-rails"
  spec.version = Shiplico::Rails::VERSION
  spec.summary = "Rails engine for the Shiplico API and its webhooks"
  spec.description = "Gives the client of Shiplico to a Rails application, checks its webhooks and calls your code for each event."
  spec.authors = [ "Shiplico" ]
  spec.homepage = "https://github.com/Shiplico/shiplico-rails"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.files = Dir["{app,config,lib}/**/*.rb", "LICENSE", "README.md", "CHANGELOG.md"]
  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/releases",
    "rubygems_mfa_required" => "true"
  }

  spec.add_dependency "railties", ">= 7.2"
  spec.add_dependency "actionpack", ">= 7.2"
  spec.add_dependency "shiplico", "~> 0.1"
end
