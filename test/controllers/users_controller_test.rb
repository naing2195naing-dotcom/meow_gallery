
require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "TestUser",
      email_address: "access-test@example.com",
      password: "Password123!"
    )

    @other_user = User.create!(
      name: "OtherUser",
      email_address: "other-test@example.com",
      password: "Password123!"
    )

    post session_path, params: {
      email_address: @user.email_address,
      password: "Password123!"
    }

    assert_redirected_to root_path
  end

  test "should not edit another user" do
    get edit_user_path(@other_user)

    assert_redirected_to user_path(@user), status: :see_other
  end

  test "should not update another user" do
    patch user_path(@other_user), params: {
      user: { name: "ChangedName" }
    }

    assert_redirected_to user_path(@user), status: :see_other
    assert_equal "OtherUser", @other_user.reload.name
  end

  test "should not destroy another user" do
    assert_no_difference("User.count") do
      delete user_path(@other_user)
    end

    assert_redirected_to user_path(@user), status: :see_other
    assert User.exists?(@other_user.id)
  end


  test "guest user cannot edit profile" do
    guest = User.guest
    sign_in_as(guest)

    get edit_user_path(guest)

    assert_redirected_to user_path(guest), status: :see_other
    assert_equal "ゲストユーザーの編集・削除はできません。", flash[:alert]
  end

  test "guest user cannot update profile" do
    guest = User.guest
    sign_in_as(guest)

    patch user_path(guest), params: {
      user: { name: "ChangedGuest" }
    }

    assert_redirected_to user_path(guest), status: :see_other
    assert_equal "ゲストユーザー", guest.reload.name
  end

  test "guest user cannot destroy account" do
    guest = User.guest
    sign_in_as(guest)

    assert_no_difference("User.count") do
      delete user_path(guest)
    end

    assert_redirected_to user_path(guest), status: :see_other
    assert User.exists?(guest.id)
  end

  test "normal user cannot change email to guest email" do
    original_email = @user.email_address

    patch user_path(@user), params: {
      user: { email_address: User::GUEST_EMAIL }
    }

    assert_response :unprocessable_entity
    assert_equal original_email, @user.reload.email_address
  end

    test "should display following list" do
    @user.following << @other_user

    get following_user_path(@user)

    assert_response :success
    assert_select "h2", text: /フォロー一覧/
    assert_select "a[href=?]",
                  user_path(@other_user), text: "プロフィール"
    assert_match @other_user.name, response.body
  end

  test "should display followers list" do
    @other_user.following << @user

    get followers_user_path(@user)

    assert_response :success
    assert_select "h2", text: /フォロワー一覧/
    assert_select "a[href=?]",
                  user_path(@other_user), text: "プロフィール"
    assert_match @other_user.name, response.body
  end

  test "should not display unrelated users" do
    @user.following << @other_user

    get following_user_path(@user)

    assert_response :success
    assert_select "a[href=?]",
                  user_path(users(:one)), count: 0
  end

  test "should remove unfollowed user from following list" do
    @user.following << @other_user

    delete user_relationship_path(@other_user)

    get following_user_path(@user)

    assert_response :success
    assert_select "a[href=?]",
                  user_path(@other_user), count: 0
  end

  test "should display empty following list" do
    get following_user_path(@user)

    assert_response :success
    assert_match "まだユーザーがいません。", response.body
  end

  test "should display empty followers list" do
    get followers_user_path(@user)

    assert_response :success
    assert_match "まだユーザーがいません。", response.body
  end

  test "guest can view following and followers lists" do
    @user.following << @other_user
    @other_user.following << @user

    sign_out
    sign_in_as(User.guest)

    get following_user_path(@user)
    assert_response :success

    get followers_user_path(@user)
    assert_response :success
  end

  test "unauthenticated user cannot view connection lists" do
    sign_out

    get following_user_path(@user)
    assert_redirected_to new_session_path

    get followers_user_path(@user)
    assert_redirected_to new_session_path
  end

  test "should not display other users email addresses" do
    @user.following << @other_user
    @other_user.following << @user

    get following_user_path(@user)
    assert_response :success
    assert_no_match @other_user.email_address, response.body

    get followers_user_path(@user)
    assert_response :success
    assert_no_match @other_user.email_address, response.body
  end
end
