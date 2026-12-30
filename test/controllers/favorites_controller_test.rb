require "test_helper"

class FavoritesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @post = posts(:one)
    @other_post = posts(:two)

    sign_in_as(@user)
  end

  test "should display favorites page" do
    get favorites_path

    assert_response :success
    assert_select "h2", text: /お気に入り一覧/
  end

  test "should display liked posts" do
    get favorites_path

    assert_response :success

    assert_select "a[href=?]",
                  post_path(@post), minimum: 1
  end

  test "should not display other user's liked posts" do
    get favorites_path

    assert_response :success

    assert_select "a[href=?]",
                  post_path(@other_post), count: 0
  end

  test "should display newly liked post" do
    post post_like_path(@other_post)

    get favorites_path

    assert_response :success

    assert_select "a[href=?]",
                  post_path(@other_post), minimum: 1
  end

  test "should remove unliked post from favorites" do
    delete post_like_path(@post)

    get favorites_path

    assert_response :success

    assert_select "a[href=?]",
                  post_path(@post), count: 0
  end

  test "should display empty favorites message" do
    @user.likes.destroy_all

    get favorites_path

    assert_response :success
    assert_match "まだお気に入りの投稿がありません。",
                 response.body
  end

  test "guest cannot access favorites page" do
    sign_out
    sign_in_as(User.guest)

    get favorites_path

    assert_redirected_to posts_path
  end

  test "unauthenticated user cannot access favorites page" do
    sign_out

    get favorites_path

    assert_redirected_to new_session_path
  end
end
