class AddReviewerToClaims < ActiveRecord::Migration[8.1]
  def change
    add_column :claims, :reviewer_id, :integer
    add_column :claims, :reviewed_at, :datetime
    add_foreign_key :claims, :users, column: :reviewer_id
    add_index :claims, :reviewer_id
  end
end
