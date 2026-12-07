require "test_helper"

class AdminTest < ActiveSupport::TestCase
  setup do
    @admin = Admin.new(
      email_address: "newadmin@example.com",
      password: "secure-password-123",
      password_confirmation: "secure-password-123"
    )
  end

  test "should be valid with valid attributes" do
    assert @admin.valid?
  end

  test "should require email address" do
    @admin.email_address = nil
    assert_not @admin.valid?
  end

  test "should reject duplicate email address" do
    @admin.email_address = admins(:one).email_address
    assert_not @admin.valid?
  end

  test "should reject invalid email address" do
    @admin.email_address = "invalid-email"
    assert_not @admin.valid?
  end

  test "should normalize email address" do
    @admin.email_address = " ADMIN@EXAMPLE.COM "
    assert_equal "admin@example.com", @admin.email_address
  end

  test "should require password" do
    @admin.password = nil
    @admin.password_digest = nil
    assert_not @admin.valid?
  end

  test "should reject password shorter than 12 characters" do
    @admin.password = "short123"
    @admin.password_confirmation = "short123"
    assert_not @admin.valid?
  end

  test "should reject mismatched password confirmation" do
    @admin.password_confirmation = "different-password"
    assert_not @admin.valid?
  end

  test "should authenticate correct password" do
    assert admins(:one).authenticate("test-password-123")
  end

  test "should reject incorrect password" do
    assert_not admins(:one).authenticate("wrong-password")
  end
end
