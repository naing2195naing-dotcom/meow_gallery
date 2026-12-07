require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = admins(:one)
    @user = users(:one)
    @other_user = users(:two)
  end

  test "admin should display user list" do
    login_as_admin

    get admin_users_path

    assert_response :success
    assert_select "h2", "会員一覧"
    assert_match @user.name, response.body
    assert_match @other_user.name, response.body
  end

  test "admin should display user details" do
    login_as_admin

    get admin_user_path(@user)

    assert_response :success
    assert_select "h2", "会員詳細"
    assert_match @user.name, response.body
    assert_match @user.email_address, response.body
  end

  test "admin should display delete button" do
    login_as_admin

    get admin_user_path(@user)

    assert_response :success
    assert_select "form[action=?]",
                  admin_user_path(@user), count: 1
  end

  test "admin should delete user" do
    login_as_admin

    assert_difference("User.count", -1) do
      delete admin_user_path(@user)
    end

    assert_redirected_to admin_users_path
    assert_not User.exists?(@user.id)
  end

  test "admin should delete associated posts and comments" do
    login_as_admin

    post_ids = @user.posts.ids
    comment_ids = (
      @user.comments.ids +
      Comment.where(post_id: post_ids).ids
    ).uniq

    delete admin_user_path(@user)

    assert_redirected_to admin_users_path
    assert_not Post.exists?(id: post_ids)
    assert_not Comment.exists?(id: comment_ids)
  end

  test "admin should not delete guest account" do
    login_as_admin
    guest = User.guest

    assert_no_difference("User.count") do
      delete admin_user_path(guest)
    end

    assert_redirected_to admin_user_path(guest)
    assert User.exists?(guest.id)
  end

  test "guest account should not display delete button" do
    login_as_admin
    guest = User.guest

    get admin_user_path(guest)

    assert_response :success
    assert_select "form[action=?]",
                  admin_user_path(guest), count: 0
  end

  test "unauthenticated user cannot access user list" do
    get admin_users_path

    assert_redirected_to admin_login_path
  end

  test "unauthenticated user cannot access user details" do
    get admin_user_path(@user)

    assert_redirected_to admin_login_path
  end

  test "unauthenticated user cannot delete user" do
    assert_no_difference("User.count") do
      delete admin_user_path(@user)
    end

    assert_redirected_to admin_login_path
  end

  test "normal user cannot access admin user list" do
    sign_in_as(@user)

    get admin_users_path

    assert_redirected_to admin_login_path
  end

  test "normal user cannot access admin user details" do
    sign_in_as(@user)

    get admin_user_path(@other_user)

    assert_redirected_to admin_login_path
  end

  test "normal user cannot delete another user" do
    sign_in_as(@user)

    assert_no_difference("User.count") do
      delete admin_user_path(@other_user)
    end

    assert_redirected_to admin_login_path
  end

  test "guest cannot access admin user list" do
    sign_in_as(User.guest)

    get admin_users_path

    assert_redirected_to admin_login_path
  end

  test "guest cannot delete user" do
    sign_in_as(User.guest)

    assert_no_difference("User.count") do
      delete admin_user_path(@user)
    end

    assert_redirected_to admin_login_path
  end

  private

  def login_as_admin
    post admin_login_path, params: {
      email_address: @admin.email_address,
      password: "test-password-123"
    }

    assert_redirected_to admin_root_path
  end
end
