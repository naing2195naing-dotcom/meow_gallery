require "test_helper"

class RelationshipTest < ActiveSupport::TestCase
  test "should create a relationship" do
    relationships(:one).destroy!

    relationship = Relationship.new(
      follower: users(:one),
      followed: users(:two)
    )

    assert relationship.save
  end

  test "should not allow duplicate relationships" do
    relationship = Relationship.new(
      follower: users(:one),
      followed: users(:two)
    )

    assert_not relationship.valid?
  end

  test "should not allow self follow" do
    relationship = Relationship.new(
      follower: users(:one),
      followed: users(:one)
    )

    assert_not relationship.valid?
  end

  test "guest should not follow other users" do
    relationship = Relationship.new(
      follower: User.guest,
      followed: users(:one)
    )

    assert_not relationship.valid?
  end

  test "users should not follow guest" do
    relationship = Relationship.new(
      follower: users(:one),
      followed: User.guest
    )

    assert_not relationship.valid?
  end

  test "should remove a relationship" do
    relationship = relationships(:one)

    assert_difference("Relationship.count", -1) do
      relationship.destroy!
    end
  end

  test "should include following users" do
    assert_includes users(:one).following, users(:two)
  end

  test "should include followers" do
    assert_includes users(:two).followers, users(:one)
  end
end
