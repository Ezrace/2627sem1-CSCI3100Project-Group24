class AddFoundLocationAndDistinguishingFeaturesToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :found_location, :string
    add_column :items, :distinguishing_features, :text
  end
end
