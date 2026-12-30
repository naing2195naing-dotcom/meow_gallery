
class UsersController < ApplicationController
  before_action :set_user, only: %i[show edit update destroy following followers]
  before_action :ensure_correct_user, only: %i[edit update destroy]
  before_action :ensure_normal_user, only: %i[edit update destroy]

  def show
end

def following
  @title = "フォロー一覧"
  @users = @user.following
                .with_attached_profile_image
                .order(:name)

  render :connections
end

def followers
  @title = "フォロワー一覧"
  @users = @user.followers
                .with_attached_profile_image
                .order(:name)

  render :connections
end

  def edit
  end


  def update
    @user.assign_attributes(user_params)

    if @user.guest?
      @user.errors.add(:email_address, "は使用できません。")
      return render :edit, status: :unprocessable_entity
    end

    if @user.save
      redirect_to user_path(@user),
                  notice: "プロフィールを更新しました。",
                  status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy!
    terminate_session
    redirect_to root_path,
                notice: "アカウントを削除しました。",
                status: :see_other
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def ensure_correct_user
    unless @user == Current.user
      redirect_to user_path(Current.user),
                  alert: "他のユーザーの情報は編集できません。",
                  status: :see_other
    end
  end

  def ensure_normal_user
    if @user.guest?
      redirect_to user_path(@user),
                  alert: "ゲストユーザーの編集・削除はできません。",
                  status: :see_other
    end
  end

  def user_params
    params.require(:user).permit(:name, :email_address, :profile_image)
  end
end
