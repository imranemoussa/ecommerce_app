class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :total, precision: 10, scale: 2, null: false
      t.string :status, default: 'pending'
      t.text :delivery_address, null: false
      t.string :phone, null: false
      t.text :notes
      t.string :order_number
      t.datetime :delivered_at

      t.timestamps
    end
    add_index :orders, :order_number, unique: true
    add_index :orders, :status
    add_index :orders, :created_at
  end
end
