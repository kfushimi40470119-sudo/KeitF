class AddPresetToTags < ActiveRecord::Migration[8.1]
  def change
    add_column :tags, :preset, :boolean, default: false, null: false
  end
end
