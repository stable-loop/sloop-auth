# frozen_string_literal: true

require_relative "auth/version"
require "devise"
require "pundit"
require "haml-rails"
require "omniauth-google-oauth2"
require "omniauth/rails_csrf_protection"
require_relative "auth/engine"

module Sloop
  module Auth
  end
end
