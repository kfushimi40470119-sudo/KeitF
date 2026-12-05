# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
["人が少ない", "物音が少ない", "席の間隔が広い", "話し声が少ない", "車の音が少ない", "BGMが小さい"].each do |name|
  tag = Tag.find_or_create_by!(name: name)
  tag.update!(preset: true)
end