require "test_helper"

class Admin::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = admins(:one)
  end

  test "should display admin login page" do
    get admin_login_path

    assert_response :success
    assert_select "h2", "管理者ログイン"
  end

  test "should login with valid credentials" do
    post admin_login_path, params: {
      email_address: @admin.email_address,
      password: "test-password-123"
    }

    assert_redirected_to admin_root_path

    follow_redirect!
    assert_response :success
    assert_select "h2", "管理者ダッシュボード"
  end

  test "should reject incorrect password" do
    post admin_login_path, params: {
      email_address: @admin.email_address,
      password: "wrong-password"
    }

    assert_response :unprocessable_entity

    get admin_root_path
    assert_redirected_to admin_login_path
  end

  test "should reject unknown email address" do
    post admin_login_path, params: {
      email_address: "unknown@example.com",
      password: "test-password-123"
    }

    assert_response :unprocessable_entity

    get admin_root_path
    assert_redirected_to admin_login_path
  end

  test "should reject blank credentials" do
    post admin_login_path, params: {
      email_address: "",
      password: ""
    }

    assert_response :unprocessable_entity
  end

  test "should logout admin" do
    post admin_login_path, params: {
      email_address: @admin.email_address,
      password: "test-password-123"
    }

    delete admin_logout_path
    assert_redirected_to admin_login_path

    get admin_root_path
    assert_redirected_to admin_login_path
  end

  test "should redirect unauthenticated admin" do
    get admin_root_path

    assert_redirected_to admin_login_path
  end

  test "normal user cannot access admin dashboard" do
    sign_in_as(users(:one))

    get admin_root_path

    assert_redirected_to admin_login_path
  end

  test "guest cannot access admin dashboard" do
    sign_in_as(User.guest)

    get admin_root_path

    assert_redirected_to admin_login_path
  end

  test "normal user credentials cannot login as admin" do
    post admin_login_path, params: {
      email_address: users(:one).email_address,
      password: "password"
    }

    assert_response :unprocessable_entity
  end

  test "signed in admin should not see login page" do
    post admin_login_path, params: {
      email_address: @admin.email_address,
      password: "test-password-123"
    }

    get admin_login_path

    assert_redirected_to admin_root_path
  end
end
