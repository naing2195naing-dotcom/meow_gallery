class Admin::DashboardsController < Admin::BaseController
  def index
    @users_count = User.where.not(email_address: User::GUEST_EMAIL).count
    @posts_count = Post.count
    @comments_count = Comment.count
  end
end
