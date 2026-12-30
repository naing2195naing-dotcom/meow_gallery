require "test_helper"

class RelationshipsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)

    sign_in_as(@user)
  end

  test "should follow another user" do
    relationships(:one).destroy!

    assert_difference("Relationship.count", 1) do
      post user_relationship_path(@other_user)
    end

    assert_redirected_to user_path(@other_user)
    assert @user.following.exists?(@other_user.id)
  end

  test "should not create duplicate follow" do
    assert_no_difference("Relationship.count") do
      post user_relationship_path(@other_user)
    end

    assert_redirected_to user_path(@other_user)
  end

  test "should unfollow another user" do
    assert_difference("Relationship.count", -1) do
      delete user_relationship_path(@other_user)
    end

    assert_redirected_to user_path(@other_user)
    assert_not @user.following.exists?(@other_user.id)
  end

  test "should not delete another user's relationship" do
    delete user_relationship_path(@other_user)

    assert_no_difference("Relationship.count") do
      delete user_relationship_path(@other_user)
    end

    assert @other_user.following.exists?(@user.id)
  end

  test "should not follow self" do
    assert_no_difference("Relationship.count") do
      post user_relationship_path(@user)
    end

    assert_redirected_to user_path(@user)
  end

  test "guest cannot follow another user" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Relationship.count") do
      post user_relationship_path(@other_user)
    end

    assert_redirected_to user_path(@other_user)
  end

  test "guest cannot unfollow another user" do
    sign_out
    sign_in_as(User.guest)

    assert_no_difference("Relationship.count") do
      delete user_relationship_path(@other_user)
    end

    assert_redirected_to user_path(@other_user)
  end

  test "should not follow guest user" do
    guest = User.guest

    assert_no_difference("Relationship.count") do
      post user_relationship_path(guest)
    end

    assert_redirected_to user_path(guest)
  end

  test "unauthenticated user cannot follow" do
    sign_out

    assert_no_difference("Relationship.count") do
      post user_relationship_path(@other_user)
    end

    assert_redirected_to new_session_path
  end

  test "unauthenticated user cannot unfollow" do
    sign_out

    assert_no_difference("Relationship.count") do
      delete user_relationship_path(@other_user)
    end

    assert_redirected_to new_session_path
  end

  test "guest cannot see follow button" do
    sign_out
    sign_in_as(User.guest)

    get user_path(@other_user)

    assert_response :success

    assert_select "form[action=?]",
                  user_relationship_path(@other_user), count: 0
  end

  test "should not display follow button on own profile" do
    get user_path(@user)

    assert_response :success

    assert_select "form[action=?]",
                  user_relationship_path(@user), count: 0
  end
end
