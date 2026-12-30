require "test_helper"

class LikesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)
    @post = posts(:one)
    @other_post = posts(:two)

    sign_in_as(@user)
  end

  test "should create like" do
    assert_difference("Like.count", 1) do
      post post_like_path(@other_post)
    end

    assert_redirected_to post_path(@other_post)
    assert @user.likes.exists?(post: @other_post)
  end

  test "should not create duplicate like" do
    assert_no_difference("Like.count") do
      post post_like_path(@post)
    end

    assert_redirected_to post_path(@post)
  end

  test "should delete own like" do
    assert_difference("Like.count", -1) do
      delete post_like_path(@post)
    end

    assert_redirected_to post_path(@post)
    assert_not @user.likes.exists?(post: @post)
  end

  test "should not delete another user's like" do
    assert_no_difference("Like.count") do
      delete post_like_path(@other_post)
    end

    assert @other_user.likes.exists?(post: @other_post)
  end

  test "guest cannot create like" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Like.count") do
      post post_like_path(@post)
    end

    assert_redirected_to posts_path
  end

  test "guest cannot delete like" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Like.count") do
      delete post_like_path(@post)
    end

    assert_redirected_to posts_path
  end

  test "unauthenticated user cannot create like" do
    sign_out

    assert_no_difference("Like.count") do
      post post_like_path(@other_post)
    end

    assert_redirected_to new_session_path
  end

  test "unauthenticated user cannot delete like" do
    sign_out

    assert_no_difference("Like.count") do
      delete post_like_path(@post)
    end

    assert_redirected_to new_session_path
  end

  test "should ignore forged user id" do
    assert_difference("Like.count", 1) do
      post post_like_path(@other_post), params: {
        user_id: @other_user.id
      }
    end

    assert @user.likes.exists?(post: @other_post)
  end

  test "guest cannot see like button" do
    sign_out
    sign_in_as(User.guest)

    get post_path(@post)

    assert_response :success

    assert_select "form[action=?]",
                  post_like_path(@post), count: 0
  end
end
