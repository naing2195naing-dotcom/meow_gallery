class RegistrationsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.guest?
      @user.errors.add(:email_address, "は使用できません。")
      return render :new, status: :unprocessable_entity
    end

    if @user.save
      start_new_session_for @user
      redirect_to root_path, notice: "アカウント登録が完了しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(
      :name,
      :email_address,
      :password,
      :password_confirmation
    )
  end
end
