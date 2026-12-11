class AddScheduleFieldsToPages < ActiveRecord::Migration[8.1]
  def change
    add_column :pages, :appears_on, :date
    add_column :pages, :expires_on, :date
    add_index :pages, [ :appears_on, :expires_on ]
  end
end
