source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby ">= 3.3.0"

# Framework & Core
gem "rails", "~> 8.1.3", ">= 8.1.3.1"
# Asset Pipeline Moderno & Hotwire
gem "propshaft"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Use Tailwind CSS [https://github.com/rails/tailwindcss-rails]
gem "tailwindcss-rails"

# APIs & Serialização
gem "jbuilder", "~> 2.13"

# Autenticação, Autorização & Segurança
gem "devise", "~> 4.9"
gem "pundit", "~> 2.4"
gem "bcrypt", "~> 3.1.7"

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# Active Storage & Processamento de Mídia
gem "image_processing", "~> 1.13"
gem "aws-sdk-s3", require: false

# Suporte de Fuso Horário para Windows
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  gem "pry-rails", "~> 0.3"
  gem "awesome_print", "~> 1.9"
  gem "dotenv-rails", "~> 3.1"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Suíte RSpec & Fábricas de Dados
  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.4"

  # Análise Estática & Padronização
  gem "rubocop-rails", require: false
  gem "rubocop-rspec", require: false
  gem "rubocop-performance", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

group :test do
  # Testes de Integração e E2E
  gem "capybara", "~> 3.40"
  gem "selenium-webdriver", "~> 4.25"
  gem "shoulda-matchers", "~> 6.4"
  gem "database_cleaner-active_record", "~> 2.2"
  gem "webmock", "~> 3.24"
  gem "vcr", "~> 6.3"
  gem "simplecov", require: false
end

gem "friendly_id", "~> 5.5", require: "friendly_id"
gem "simple_form", "~> 5.3", require: "simple_form"
gem "pagy", "~> 43.6"
