require "test_helper"

class SearchesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @post = posts(:one)

    @post.update_columns(
      title: "Cute Cat",
      body: "Happy kitten"
    )

    sign_in_as(@user)
  end

  test "should search posts by title" do
    get search_path, params: { keyword: "Cute", target: "post" }

    assert_response :success
    assert_select "h5", text: "Cute Cat"
  end

  test "should search posts by body" do
    get search_path, params: { keyword: "kitten", target: "post" }

    assert_response :success
    assert_select "h5", text: "Cute Cat"
  end

  test "should search users by name" do
    get search_path, params: { keyword: "TestUserOne", target: "user" }

    assert_response :success
    assert_select "h5", text: "TestUserOne"
    assert_select "h5", text: "TestUserTwo", count: 0
  end

  test "should display no matching posts" do
    get search_path, params: { keyword: "zzzz9999", target: "post" }

    assert_response :success
    assert_match "該当する投稿が見つかりませんでした。", response.body
  end

  test "should display no matching users" do
    get search_path, params: { keyword: "zzzz9999", target: "user" }

    assert_response :success
    assert_match "該当するユーザーが見つかりませんでした。", response.body
  end

  test "should handle blank keyword" do
    get search_path, params: { keyword: " ", target: "post" }

    assert_response :success
    assert_match "キーワードを入力してください。", response.body
  end

  test "should handle invalid search target" do
    get search_path, params: { keyword: "Cat", target: "invalid" }

    assert_response :success
    assert_match "検索対象を選択してください。", response.body
  end

  test "guest can search posts" do
    sign_out
    sign_in_as(User.guest)

    get search_path, params: { keyword: "Cute", target: "post" }

    assert_response :success
    assert_select "h5", text: "Cute Cat"
  end

  test "guest account should not appear in user search" do
    guest = User.guest

    get search_path, params: { keyword: guest.name, target: "user" }

    assert_response :success
    assert_select "h5", text: guest.name, count: 0
  end

  test "unauthenticated user cannot search" do
    sign_out

    get search_path, params: { keyword: "Cat", target: "post" }

    assert_redirected_to new_session_path
  end

  test "should safely handle SQL injection input" do
    get search_path, params: {
      keyword: "' OR 1=1 --",
      target: "post"
    }

    assert_response :success
    assert_match "該当する投稿が見つかりませんでした。", response.body
  end

  test "should escape SQL wildcard characters" do
    get search_path, params: { keyword: "%", target: "post" }

    assert_response :success
    assert_match "該当する投稿が見つかりませんでした。", response.body
  end
    test "should find posts containing literal wildcard characters" do
    @post.update_columns(title: "Cat 100%_Cute!")

    [ "%", "_", "!" ].each do |keyword|
      get search_path, params: {
        keyword: keyword,
        target: "post"
      }

      assert_response :success
      assert_select "h5", text: "Cat 100%_Cute!"
      assert_select ".meow-card h5", count: 1
    end
  end

  test "should find users containing literal wildcard characters" do
    @user.update!(name: "Cat_100%!")

    [ "%", "_", "!" ].each do |keyword|
      get search_path, params: {
        keyword: keyword,
        target: "user"
      }

      assert_response :success
      assert_select "h5", text: "Cat_100%!"
      assert_select ".meow-card h5", count: 1
    end
  end
end
