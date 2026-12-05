class SearchesController < ApplicationController
  def index
    @keyword = params[:keyword].to_s.strip
    @target = params[:target].to_s

    @posts = Post.none
    @users = User.none

    return if @keyword.blank?

    keyword = "%#{ActiveRecord::Base.sanitize_sql_like(@keyword, "!")}%"

    case @target
    when "post"
      @posts = Post.includes(:user)
                   .with_attached_image
                   .where("title LIKE :keyword ESCAPE '!' OR body LIKE :keyword ESCAPE '!'",
                          keyword: keyword)
                   .order(created_at: :desc)
    when "user"
      @users = User.where.not(email_address: User::GUEST_EMAIL)
                   .where("name LIKE ? ESCAPE '!'", keyword)
                   .order(:name)
    end
  end
end
