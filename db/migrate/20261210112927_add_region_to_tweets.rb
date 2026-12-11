class AddRegionToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :region, :string
  end
end
