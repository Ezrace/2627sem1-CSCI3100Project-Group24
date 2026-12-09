class AddLostAndFoundConstraints < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :email,
              unique: true

    add_index :facilities, :name,
              unique: true

    add_index :collection_records, :claim_id,
              unique: true,
              name: "unique_collection_per_claim"

    add_index :claims, :item_id,
              unique: true,
              where: "status IN ('pending', 'approved')",
              name: "unique_active_claim_per_item"
  end
end
