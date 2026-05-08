ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "minitest/spec"
require "vcr"
require "mocha/minitest"

VCR.configure do |config|
  config.cassette_library_dir = "test/vcr_cassettes"
  config.filter_sensitive_data("<WEATHER_API_KEY>") { ENV["WEATHER_API_KEY"] }
  config.hook_into :webmock

  # Ignored because it was raising some sessions issues
  config.ignore_localhost = true
end

module ActiveSupport
  class TestCase
    # It's commented because of VCR, does not work correctly with it
    # Run tests in parallel with specified workers
    # parallelize(workers: :number_of_processors)

    # Add more helper methods to be used by all tests here
    extend Minitest::Spec::DSL
  end
end
