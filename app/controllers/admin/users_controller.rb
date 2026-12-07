class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: %i[show destroy]

  def index
    @users = User.order(created_at: :desc)
  end

  def show
    @posts_count = @user.posts.count
    @comments_count = @user.comments.count
  end

  def destroy
    if @user.guest?
      redirect_to admin_user_path(@user),
                  alert: "ゲストユーザーは削除できません。",
                  status: :see_other
      return
    end

    @user.destroy!

    redirect_to admin_users_path,
                notice: "会員の退会処理が完了しました。",
                status: :see_other
  end

  private

  def set_user
    @user = User.find(params[:id])
  end
end
