class Admin::SessionsController < Admin::BaseController
  skip_before_action :require_admin_authentication,
                     only: %i[new create]

  rate_limit to: 5, within: 3.minutes, only: :create,
             with: -> {
               redirect_to admin_login_path,
                           alert: "時間をおいて再度お試しください。"
             }

  def new
    redirect_to admin_root_path if admin_signed_in?
  end

  def create
    admin = Admin.find_by(email_address: params[:email_address])

    if admin&.authenticate(params[:password].to_s)
      reset_session
      session[:admin_id] = admin.id

      redirect_to admin_root_path,
                  notice: "管理者としてログインしました。",
                  status: :see_other
    else
      flash.now[:alert] = "メールアドレスまたはパスワードが正しくありません。"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session

    redirect_to admin_login_path,
                notice: "ログアウトしました。",
                status: :see_other
  end
end
