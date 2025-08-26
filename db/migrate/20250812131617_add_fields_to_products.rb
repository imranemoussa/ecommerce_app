class AddFieldsToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :stock_quantity, :integer, default: 0
    add_column :products, :sku, :string
    add_column :products, :featured, :boolean, default: false
    add_column :products, :meta_title, :string
    add_column :products, :meta_description, :text
    
    add_index :products, :sku, unique: true
    add_index :products, :active
    add_index :products, :featured
  end
end
