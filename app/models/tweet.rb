class Tweet < ApplicationRecord
    REGIONS = %w[北海道 東北 関東 中部 近畿 中国 四国 九州・沖縄 海外].freeze
    TIME_SLOTS = {
      "朝（5〜10時台）" => %w[5 6 7 8 9 10],
      "昼（11〜15時台）" => %w[11 12 13 14 15],
      "夕方（16〜19時台）" => %w[16 17 18 19],
      "夜・深夜（20〜4時台）" => %w[20 21 22 23 0 1 2 3 4]
    }.freeze

    belongs_to :user
    has_many :likes, dependent: :destroy
    has_many :liked_users, through: :likes, source: :user
    has_one_attached :image
    validates :title, presence: true, length: { maximum: 50 }
    validates :region, presence: true
    validates :region, inclusion: { in: REGIONS }, allow_blank: true
    validates :area, presence: true, length: { maximum: 100 }
    validates :visit_time, presence: true
    validates :visit_time, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 23 }, allow_blank: true
    validates :body, length: { maximum: 1000 }
    validate :acceptable_image
    has_many :tweet_tag_relations, dependent: :destroy
    has_many :tags, through: :tweet_tag_relations, dependent: :destroy
    has_many :comments, dependent: :destroy

    private

    def acceptable_image
      return unless image.attached?

      unless image.content_type.in?(%w[image/jpeg image/png image/webp])
        errors.add(:image, "はJPEG、PNG、WebP形式のファイルを選択してください")
      end

      if image.byte_size > 5.megabytes
        errors.add(:image, "は5MB以下のファイルを選択してください")
      end
    end
end