require "test_helper"

class CommentTest < ActiveSupport::TestCase
  setup do
    @comment = Comment.new(
      user: users(:one),
      post: posts(:one),
      body: "かわいい猫ちゃんですね！"
    )
  end

  test "should be valid with valid attributes" do
    assert @comment.valid?
  end

  test "should require body" do
    @comment.body = nil
    assert_not @comment.valid?
  end

  test "should reject blank body" do
    @comment.body = " "
    assert_not @comment.valid?
  end

  test "should allow body with 500 characters" do
    @comment.body = "a" * 500
    assert @comment.valid?
  end

  test "should reject body longer than 500 characters" do
    @comment.body = "a" * 501
    assert_not @comment.valid?
  end

  test "should require user" do
    @comment.user = nil
    assert_not @comment.valid?
  end

  test "should require post" do
    @comment.post = nil
    assert_not @comment.valid?
  end
end
