require "test_helper"

class PostTest < ActiveSupport::TestCase
  setup do
    @post = Post.new(
      user: users(:one),
      title: "かわいい猫ちゃん",
      body: "今日も元気いっぱいです！"
    )

    @post.image.attach(
      io: StringIO.new(
        File.binread(Rails.root.join("test/fixtures/files/cat.png"))
      ),
      filename: "cat.png",
      content_type: "image/png"
    )
  end

  test "valid post" do
    assert @post.valid?
  end

  test "title must be present" do
    @post.title = ""
    assert_not @post.valid?
  end

  test "title must not exceed 100 characters" do
    @post.title = "a" * 101
    assert_not @post.valid?
  end

  test "body must be present" do
    @post.body = ""
    assert_not @post.valid?
  end

  test "body must not exceed 1000 characters" do
    @post.body = "a" * 1001
    assert_not @post.valid?
  end

  test "user must be present" do
    @post.user = nil
    assert_not @post.valid?
  end

  test "image must be attached" do
    @post.image.detach
    assert_not @post.valid?
  end

  test "image must have an acceptable content type" do
    @post.image.attach(
      io: StringIO.new("Invalid image"),
      filename: "sample.txt",
      content_type: "text/plain",
      identify: false
    )

    assert_not @post.valid?
    assert @post.errors[:image].any?
  end

  test "image must not exceed 5MB" do
    @post.image.attach(
      io: StringIO.new("a" * (5.megabytes + 1)),
      filename: "large.png",
      content_type: "image/png",
      identify: false
    )

    assert_not @post.valid?
    assert @post.errors[:image].any?
  end

    test "should destroy likes when post is deleted" do
    post = posts(:one)
    like = likes(:one)

    post.destroy!

    assert_not Post.exists?(post.id)
    assert_not Like.exists?(like.id)
    assert_not Like.exists?(post_id: post.id)
  end

  test "should not destroy unrelated likes when post is deleted" do
    post = posts(:one)
    other_like = likes(:two)

    post.destroy!

    assert Like.exists?(other_like.id)
    assert Post.exists?(posts(:two).id)
    assert User.exists?(users(:one).id)
  end
end
