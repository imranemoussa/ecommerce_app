class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.decimal :price, precision: 10, scale: 3, null: false
      t.references :category, null: false, foreign_key: true
      t.boolean :active, default: true

      t.timestamps
    end
    add_index :products, :name
    add_index :products, :price
  end
end
