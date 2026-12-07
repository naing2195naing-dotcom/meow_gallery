
require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get signup_url
    assert_response :success
  end

  test "cannot register with guest email" do
    assert_no_difference("User.count") do
      post signup_path, params: {
        user: {
          name: "FakeGuest",
          email_address: User::GUEST_EMAIL,
          password: "Password123!",
          password_confirmation: "Password123!"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_nil cookies[:session_id]
  end

  test "cannot register with normalized guest email" do
    assert_no_difference("User.count") do
      post signup_path, params: {
        user: {
          name: "FakeGuest",
          email_address: " GUEST@EXAMPLE.COM ",
          password: "Password123!",
          password_confirmation: "Password123!"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_nil cookies[:session_id]
  end
end
