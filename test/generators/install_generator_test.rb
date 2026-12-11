require "test_helper"
require "generators/radiant_scheduler/install/install_generator"

class InstallGeneratorTest < Rails::Generators::TestCase
  tests RadiantScheduler::Generators::InstallGenerator
  destination File.expand_path("../../tmp/generators", __dir__)
  setup :prepare_destination

  test "adds schedule columns to pages by default" do
    run_generator
    assert_migration "db/migrate/add_schedule_fields_to_pages.rb" do |migration|
      assert_match "class AddScheduleFieldsToPages < ActiveRecord::Migration[#{ActiveRecord::Migration.current_version}]", migration
      assert_match "add_column :pages, :appears_on, :date", migration
      assert_match "add_column :pages, :expires_on, :date", migration
    end
  end

  test "accepts another table" do
    run_generator %w[articles]
    assert_migration "db/migrate/add_schedule_fields_to_articles.rb", /add_column :articles, :expires_on, :date/
  end

  test "accepts a model name" do
    run_generator %w[NewsItem]
    assert_migration "db/migrate/add_schedule_fields_to_news_items.rb", /add_column :news_items, :appears_on, :date/
  end
end
