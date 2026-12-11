ENV["RAILS_ENV"] = "test"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [ File.expand_path("../test/dummy/db/migrate", __dir__) ]
require "rails/test_help"

ActiveSupport::TestCase.fixture_paths = [ File.expand_path("fixtures", __dir__) ]
ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths

class ActiveSupport::TestCase
  fixtures :all

  # The fixtures use fixed dates around this day, so every test sees the same
  # mix of expired, visible and not-yet-published pages.
  TODAY = Date.new(2026, 6, 15)

  setup { travel_to TODAY }
  teardown { travel_back }

  VISIBLE   = %i[home blank_schedule visible visible_blank_start visible_blank_end appears_today].freeze
  INVISIBLE = %i[expired expired_blank_start unappeared unappeared_blank_end expires_today].freeze
end
