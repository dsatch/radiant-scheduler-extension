# The columns are there on a site that had the old extension.
class AddScheduleFields < ActiveRecord::Migration[8.0]
  def up
    %i[appears_on expires_on].each { add_column :pages, _1, :date unless column_exists?(:pages, _1) }
  end

  # The site's dates stay.
  def down; end
end
