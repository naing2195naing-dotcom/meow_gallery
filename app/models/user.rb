
class User < ApplicationRecord
  GUEST_EMAIL = "guest@example.com".freeze

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy

    has_many :liked_posts, through: :likes, source: :post
      has_many :active_relationships,
           class_name: "Relationship",
           foreign_key: :follower_id,
           dependent: :destroy

  has_many :passive_relationships,
           class_name: "Relationship",
           foreign_key: :followed_id,
           dependent: :destroy

  has_many :following,
           through: :active_relationships,
           source: :followed

  has_many :followers,
           through: :passive_relationships,
           source: :follower

  has_one_attached :profile_image

  validates :name, presence: true
  validates :email_address,
            presence: true,
            uniqueness: { message: "は既に登録されています。" }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validate :acceptable_profile_image

  def self.guest
    find_or_create_by!(email_address: GUEST_EMAIL) do |user|
      user.name = "ゲストユーザー"
      user.password = SecureRandom.urlsafe_base64(32)
    end
  end

  def guest?
    email_address == GUEST_EMAIL
  end

  private

  def acceptable_profile_image
    return unless profile_image.attached?

    unless profile_image.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:profile_image, "はJPEG、PNG、WebP形式のみ使用できます。")
    end

    if profile_image.byte_size > 5.megabytes
      errors.add(:profile_image, "は5MB以下にしてください。")
    end
  end
end
