class CreatePages < ActiveRecord::Migration[8.0]
  def change
    create_table :pages do |t|
      t.string :title, null: false
      t.string :slug, null: false, index: { unique: true }
      t.references :parent, foreign_key: { to_table: :pages }
      t.timestamps
    end
  end
end
