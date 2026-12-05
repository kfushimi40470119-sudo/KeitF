class AddLocationToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :latitude, :float
    add_column :tweets, :longitude, :float
  end
end
