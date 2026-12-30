require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "should destroy likes when user is deleted" do
    user = users(:one)

    like = Like.create!(
      user: user,
      post: posts(:two)
    )

    user.destroy!

    assert_not User.exists?(user.id)
    assert_not Like.exists?(like.id)
    assert_not Like.exists?(user_id: user.id)
    assert Post.exists?(posts(:two).id)
  end

  test "should destroy following relationships when user is deleted" do
    user = users(:one)
    relationship = relationships(:one)

    user.destroy!

    assert_not Relationship.exists?(relationship.id)
    assert_not Relationship.exists?(follower_id: user.id)
  end

  test "should destroy follower relationships when user is deleted" do
    user = users(:one)
    relationship = relationships(:two)

    user.destroy!

    assert_not Relationship.exists?(relationship.id)
    assert_not Relationship.exists?(followed_id: user.id)
  end

  test "should not destroy other users when user is deleted" do
    user = users(:one)
    other_user = users(:two)

    user.destroy!

    assert User.exists?(other_user.id)
  end
end
