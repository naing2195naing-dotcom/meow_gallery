class Relationship < ApplicationRecord
  belongs_to :follower, class_name: "User"
  belongs_to :followed, class_name: "User"

  validates :follower_id,
            uniqueness: { scope: :followed_id }

  validate :cannot_follow_self
  validate :cannot_involve_guest

  private

  def cannot_follow_self
    if follower_id == followed_id
      errors.add(:base, "自分自身をフォローすることはできません。")
    end
  end

  def cannot_involve_guest
    if follower&.guest? || followed&.guest?
      errors.add(:base, "ゲストユーザーはフォロー機能を利用できません。")
    end
  end
end
