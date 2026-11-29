# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"

class InitTest < Minitest::Test
  EXECUTABLE = File.expand_path("../exe/sloop-auth", __dir__)

  def setup
    @directory = Dir.mktmpdir("sloop-auth-init")
    FileUtils.mkdir_p(File.join(@directory, "config"))
    FileUtils.mkdir_p(File.join(@directory, "bin"))
    File.write(File.join(@directory, "config/routes.rb"), <<~RUBY)
      Rails.application.routes.draw do
        if defined?(Devise) && Devise.mappings.key?(:user)
          authenticated :user do
            root "docs#index", as: :authenticated_root
          end
        end
        root "docs#landing"
      end
    RUBY
    File.write(File.join(@directory, "bin/rails"), "exit 0\n")
    FileUtils.chmod(0o755, File.join(@directory, "bin/rails"))
  end

  def teardown
    FileUtils.remove_entry(@directory)
  end

  def test_auth_routes_precede_skeleton_and_are_idempotent
    2.times do
      stdout, stderr, status = Open3.capture3(RbConfig.ruby, EXECUTABLE, "init", chdir: @directory)
      assert status.success?, stderr
      assert_includes stdout, "google_oauth_client_id"
      assert_includes stdout, "google_oauth_client_secret"
      assert_includes stdout, "google_oauth_refresh_token"
    end
    routes = File.read(File.join(@directory, "config/routes.rb"))
    assert_equal 1, routes.scan("devise_for :users").length
    assert_operator routes.index("devise_for :users"), :<, routes.index("authenticated :user")
    assert_equal 1, routes.scan('root "docs#landing"').length
    refute File.exist?(File.join(@directory, "config/features.yml"))
  end
end
