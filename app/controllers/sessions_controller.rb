
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create guest_login]

  rate_limit to: 10, within: 3.minutes, only: %i[create guest_login], with: -> { redirect_to new_session_path, alert: "しばらく時間をおいてから、再度お試しください。" }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "メールアドレスまたはパスワードが正しくありません。"
    end
  end

  def guest_login
    user = User.guest
    start_new_session_for user

    redirect_to root_path,
                notice: "ゲストユーザーとしてログインしました。",
                status: :see_other
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
