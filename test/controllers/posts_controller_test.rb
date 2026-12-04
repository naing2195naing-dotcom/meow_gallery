require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @other_user = users(:two)

    @post = @user.posts.build(
      title: "かわいい猫ちゃん",
      body: "今日も元気です！"
    )

    @post.image.attach(
      io: StringIO.new(
        File.binread(Rails.root.join("test/fixtures/files/cat.png"))
      ),
      filename: "cat.png",
      content_type: "image/png"
    )

    @post.save!
    sign_in_as(@user)
  end

  test "should get index" do
    get posts_path
    assert_response :success
    assert_select "h5", text: @post.title
  end

  test "should show post" do
    get post_path(@post)
    assert_response :success
    assert_select "h2", text: @post.title
  end

  test "should get new" do
    get new_post_path
    assert_response :success
  end

  test "should create post" do
    assert_difference("Post.count", 1) do
      post posts_path, params: {
        post: {
          title: "新しい投稿",
          body: "猫の写真です。",
          image: fixture_file_upload("cat.png", "image/png"),
          user_id: @other_user.id
        }
      }
    end

    created_post = Post.order(:id).last

    assert_equal @user.id, created_post.user_id
    assert created_post.image.attached?
    assert_redirected_to post_path(created_post)
  end

  test "should not create invalid post" do
    assert_no_difference("Post.count") do
      post posts_path, params: {
        post: {
          title: "",
          body: ""
        }
      }
    end

    assert_response 422
  end

  test "should get edit" do
    get edit_post_path(@post)
    assert_response :success
  end

  test "should update own post" do
    image_id = @post.image.blob.id

    patch post_path(@post), params: {
      post: {
        title: "更新したタイトル",
        body: "更新した本文"
      }
    }

    assert_redirected_to post_path(@post)
    assert_equal "更新したタイトル", @post.reload.title
    assert_equal image_id, @post.image.blob.id
  end

  test "should not update with invalid title" do
    original_title = @post.title

    patch post_path(@post), params: {
      post: { title: "" }
    }

    assert_response 422
    assert_equal original_title, @post.reload.title
  end

  test "should destroy own post" do
    assert_difference("Post.count", -1) do
      delete post_path(@post)
    end

    assert_redirected_to posts_path
  end

  test "other user cannot access edit page" do
    sign_in_as(@other_user)

    get edit_post_path(@post)

    assert_redirected_to posts_path
    assert_equal "他のユーザーの投稿は編集・削除できません。", flash[:alert]
  end

  test "other user cannot update post" do
    sign_in_as(@other_user)
    original_title = @post.title

    patch post_path(@post), params: {
      post: { title: "不正な変更" }
    }

    assert_redirected_to posts_path
    assert_equal original_title, @post.reload.title
  end

  test "other user cannot destroy post" do
    sign_in_as(@other_user)

    assert_no_difference("Post.count") do
      delete post_path(@post)
    end

    assert_redirected_to posts_path
  end

  test "guest can view posts" do
    sign_in_as(User.guest)

    get posts_path
    assert_response :success

    get post_path(@post)
    assert_response :success
  end

  test "guest cannot access new page" do
    sign_in_as(User.guest)

    get new_post_path

    assert_redirected_to posts_path
    assert_equal "ゲストユーザーは閲覧のみ可能です。", flash[:alert]
  end

  test "guest cannot create post" do
    sign_in_as(User.guest)

    assert_no_difference("Post.count") do
      post posts_path, params: {
        post: {
          title: "ゲスト投稿",
          body: "投稿テスト",
          image: fixture_file_upload("cat.png", "image/png")
        }
      }
    end

    assert_redirected_to posts_path
  end

  test "guest cannot access edit page" do
    sign_in_as(User.guest)

    get edit_post_path(@post)

    assert_redirected_to posts_path
  end

  test "guest cannot update post" do
    sign_in_as(User.guest)
    original_title = @post.title

    patch post_path(@post), params: {
      post: { title: "ゲストによる変更" }
    }

    assert_redirected_to posts_path
    assert_equal original_title, @post.reload.title
  end

  test "guest cannot destroy post" do
    sign_in_as(User.guest)

    assert_no_difference("Post.count") do
      delete post_path(@post)
    end

    assert_redirected_to posts_path
  end

  test "unauthenticated user cannot access posts" do
    sign_out

    get posts_path

    assert_redirected_to new_session_path
  end
    test "should not update with invalid image" do
    original_image_id = @post.image.blob.id

    patch post_path(@post), params: {
      post: {
        image: fixture_file_upload("invalid.txt", "text/plain")
      }
    }

    assert_response 422
    assert_equal original_image_id, @post.reload.image.blob.id
  end
end
