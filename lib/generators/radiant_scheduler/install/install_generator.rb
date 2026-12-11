require "rails/generators"
require "rails/generators/active_record"

module RadiantScheduler
  module Generators
    # rails generate radiant_scheduler:install [TABLE]
    #
    # Adds the appears_on and expires_on date columns to TABLE (default: pages).
    class InstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      argument :table, type: :string, default: "pages",
        desc: "Table to add the publish and expiry date columns to"

      def create_migration_file
        migration_template "add_schedule_fields.rb.tt",
          File.join(db_migrate_path, "add_schedule_fields_to_#{table_name}.rb")
      end

      def show_next_steps
        say <<~TEXT

          Next:
            1. bin/rails db:migrate
            2. In your #{table_name.classify} model:   include RadiantScheduler::Schedulable
            3. In the public controller:  include RadiantScheduler::ControllerScheduling
                                          only_show_published #{table_name.classify}
            4. In the edit form:          <%= render "radiant_scheduler/fields", form: form %>
        TEXT
      end

      private

      def table_name
        table.tableize.tr("/", "_")
      end

      def migration_version
        "[#{ActiveRecord::Migration.current_version}]"
      end
    end
  end
end
