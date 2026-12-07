require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)
    @post = posts(:one)

    @comment = @post.comments.create!(
      user: @user,
      body: "かわいい猫ちゃん！"
    )

    @other_comment = @post.comments.create!(
      user: @other_user,
      body: "素敵な写真ですね！"
    )

    sign_in_as(@user)
  end

  test "should create comment" do
    assert_difference("Comment.count", 1) do
      post post_comments_path(@post), params: {
        comment: { body: "とてもかわいいです！" }
      }
    end

    assert_redirected_to post_path(@post)
    assert_equal @user, Comment.last.user
    assert_equal @post, Comment.last.post
  end

  test "should not create blank comment" do
    assert_no_difference("Comment.count") do
      post post_comments_path(@post), params: {
        comment: { body: "" }
      }
    end

    assert_redirected_to post_path(@post)
  end

  test "should not create comment longer than 500 characters" do
    assert_no_difference("Comment.count") do
      post post_comments_path(@post), params: {
        comment: { body: "a" * 501 }
      }
    end

    assert_redirected_to post_path(@post)
  end

  test "should delete own comment" do
    assert_difference("Comment.count", -1) do
      delete post_comment_path(@post, @comment)
    end

    assert_redirected_to post_path(@post)
    assert_not Comment.exists?(@comment.id)
  end

  test "should not delete another user's comment" do
    assert_no_difference("Comment.count") do
      delete post_comment_path(@post, @other_comment)
    end

    assert_redirected_to post_path(@post)
    assert Comment.exists?(@other_comment.id)
  end

  test "guest cannot create comment" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Comment.count") do
      post post_comments_path(@post), params: {
        comment: { body: "Guest comment" }
      }
    end

    assert_redirected_to posts_path
  end

  test "guest cannot delete comment" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Comment.count") do
      delete post_comment_path(@post, @comment)
    end

    assert_redirected_to posts_path
  end

  test "unauthenticated user cannot create comment" do
    sign_out

    assert_no_difference("Comment.count") do
      post post_comments_path(@post), params: {
        comment: { body: "Unauthorized comment" }
      }
    end

    assert_redirected_to new_session_path
  end

  test "unauthenticated user cannot delete comment" do
    sign_out

    assert_no_difference("Comment.count") do
      delete post_comment_path(@post, @comment)
    end

    assert_redirected_to new_session_path
  end

  test "should not delete comment belonging to another post" do
    assert_no_difference("Comment.count") do
      delete post_comment_path(posts(:two), @comment)
    end

    assert_response :not_found
  end

  test "should ignore forged user id" do
    assert_difference("Comment.count", 1) do
      post post_comments_path(@post), params: {
        comment: {
          body: "Test comment",
          user_id: @other_user.id
        }
      }
    end

    assert_equal @user, Comment.last.user
  end
    test "should display comments on post detail page" do
    get post_path(@post)

    assert_response :success
    assert_match @comment.body, response.body
    assert_match @other_comment.body, response.body

    assert_select "form[action=?]",
                  post_comments_path(@post), count: 1

    assert_select "textarea[name='comment[body]']", count: 1
  end

  test "should display delete button only for own comment" do
    get post_path(@post)

    assert_response :success

    assert_select "form[action=?]",
                  post_comment_path(@post, @comment), count: 1

    assert_select "form[action=?]",
                  post_comment_path(@post, @other_comment), count: 0
  end

  test "guest can view comments but cannot create or delete" do
    sign_out
    sign_in_as(User.guest)

    get post_path(@post)

    assert_response :success
    assert_match @comment.body, response.body
    assert_match @other_comment.body, response.body

    assert_select "form[action=?]",
                  post_comments_path(@post), count: 0

    assert_select "form[action=?]",
                  post_comment_path(@post, @comment), count: 0

    assert_select "textarea[name='comment[body]']", count: 0
  end
end
