class LikesController < ApplicationController
  before_action :ensure_normal_user
  before_action :set_post

  def create
  begin
    Current.user.likes.find_or_create_by!(post: @post)
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
    raise unless Current.user.likes.exists?(post: @post)
  end

  redirect_to post_path(@post), status: :see_other
end

  def destroy
    like = Current.user.likes.find_by(post: @post)
    like&.destroy!

    redirect_to post_path(@post), status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def ensure_normal_user
    if Current.user.guest?
      redirect_to posts_path,
        alert: "ゲストユーザーは閲覧のみ可能です。",
        status: :see_other
    end
  end
end
