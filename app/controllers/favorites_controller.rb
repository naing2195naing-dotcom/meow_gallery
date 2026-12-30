class FavoritesController < ApplicationController
  before_action :ensure_normal_user

  def index
    @posts = Current.user.liked_posts
                         .includes(:user)
                         .with_attached_image
                         .order("likes.created_at DESC")
  end

  private

  def ensure_normal_user
    if Current.user.guest?
      redirect_to posts_path,
                  alert: "ゲストユーザーは閲覧のみ可能です。",
                  status: :see_other
    end
  end
end
