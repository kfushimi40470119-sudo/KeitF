class Tag < ApplicationRecord
    validates :name, presence: true
    validates :name, format: { without: /[[:space:]]/ }
    has_many :tweet_tag_relations, dependent: :destroy
    has_many :tweets, through: :tweet_tag_relations, dependent: :destroy
end
