class Admin::BaseController < ApplicationController
  allow_unauthenticated_access

  layout "admin"

  before_action :require_admin_authentication

  helper_method :current_admin, :admin_signed_in?

  private

  def current_admin
    @current_admin ||= Admin.find_by(id: session[:admin_id])
  end

  def admin_signed_in?
    current_admin.present?
  end

  def require_admin_authentication
    unless admin_signed_in?
      redirect_to admin_login_path,
                  alert: "管理者としてログインしてください。"
    end
  end
end
