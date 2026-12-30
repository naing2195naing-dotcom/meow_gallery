class RelationshipsController < ApplicationController
  before_action :set_user
  before_action :ensure_normal_user

  def create
  begin
    Current.user.active_relationships.find_or_create_by!(
      followed: @user
    )
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
    raise unless Current.user.active_relationships.exists?(
      followed: @user
    )
  end

  redirect_to user_path(@user), status: :see_other
end

  def destroy
    relationship = Current.user.active_relationships.find_by(
      followed: @user
    )

    relationship&.destroy!

    redirect_to user_path(@user), status: :see_other
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  end

  def ensure_normal_user
    if Current.user.guest? || @user.guest? || Current.user == @user
      redirect_to user_path(@user),
                  alert: "このユーザーにはフォロー操作ができません。",
                  status: :see_other
    end
  end
end
