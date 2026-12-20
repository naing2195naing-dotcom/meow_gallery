class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :liked_users, through: :likes, source: :user
  has_one_attached :image

  validates :title, presence: true, length: { maximum: 100 }
  validates :body, presence: true, length: { maximum: 1000 }

  validate :acceptable_image

  private

  def acceptable_image
    unless image.attached?
      errors.add(:image, "を選択してください。")
      return
    end

    unless image.blob.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:image, "はJPEG、PNG、WebP形式にしてください。")
    end

    if image.blob.byte_size > 5.megabytes
      errors.add(:image, "は5MB以下にしてください。")
    end
  end
end
