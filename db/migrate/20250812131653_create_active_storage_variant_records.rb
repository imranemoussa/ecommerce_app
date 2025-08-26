class CreateActiveStorageVariantRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :active_storage_variant_records do |t|
      t.timestamps
    end
  end
end
