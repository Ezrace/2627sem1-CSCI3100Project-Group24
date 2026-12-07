class CreateCollectionRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :collection_records do |t|
      t.references :claim, null: false, foreign_key: true
      t.integer :staff_id
      t.datetime :collected_at

      t.timestamps
    end
  end
end
