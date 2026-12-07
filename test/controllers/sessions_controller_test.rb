require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = User.take }

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "create with invalid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "destroy" do
    sign_in_as(User.take)

    delete logout_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end


  test "guest login succeeds" do
    assert_difference("User.count", 1) do
      post guest_login_path
    end

    assert_redirected_to root_path
    assert cookies[:session_id]

    guest = User.find_by!(email_address: User::GUEST_EMAIL)
    assert_equal "ゲストユーザー", guest.name
    assert guest.guest?

    get user_path(guest)
    assert_response :success
    assert_select "h2", text: "マイページ 🐾"
  end

  test "guest login does not create duplicate users" do
    guest = User.guest

    assert_no_difference("User.count") do
      post guest_login_path
    end

    assert_redirected_to root_path
    assert cookies[:session_id]
    assert_equal guest.id, User.guest.id
  end
end
