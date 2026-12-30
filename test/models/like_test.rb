require "test_helper"

class LikeTest < ActiveSupport::TestCase
  test "should create a like" do
    like = Like.new(
      user: users(:one),
      post: posts(:two)
    )

    assert like.save
  end

  test "should not allow duplicate likes" do
    like = Like.new(
      user: users(:one),
      post: posts(:one)
    )

    assert_not like.valid?
  end

  test "should require a user" do
    like = Like.new(post: posts(:one))

    assert_not like.valid?
  end

  test "should require a post" do
    like = Like.new(user: users(:one))

    assert_not like.valid?
  end

  test "should remove a like" do
    like = likes(:one)

    assert_difference("Like.count", -1) do
      like.destroy!
    end
  end

  test "should include liked posts" do
    assert_includes users(:one).liked_posts, posts(:one)
  end
end
