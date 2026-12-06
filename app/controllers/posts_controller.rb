class PostsController < ApplicationController
  before_action :ensure_normal_user, only: %i[new create edit update destroy]
  before_action :set_post, only: %i[show edit update destroy]
  before_action :ensure_correct_user, only: %i[edit update destroy]

  def index
    @posts = Post.includes(:user).with_attached_image.order(created_at: :desc)
  end

  def show
    @comments = @post.comments.includes(:user).order(created_at: :asc)
    @comment = @post.comments.build
  end

  def new
    @post = Current.user.posts.build
  end

  def create
    @post = Current.user.posts.build(post_params)

    if @post.save
      redirect_to post_path(@post), notice: "投稿が完了しました。", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to post_path(@post), notice: "投稿を更新しました。", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy!
    redirect_to posts_path, notice: "投稿を削除しました。", status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.require(:post).permit(:title, :body, :image)
  end

  def ensure_normal_user
    if Current.user.guest?
      redirect_to posts_path,
                  alert: "ゲストユーザーは閲覧のみ可能です。",
                  status: :see_other
    end
  end

  def ensure_correct_user
    unless @post.user == Current.user
      redirect_to posts_path,
                  alert: "他のユーザーの投稿は編集・削除できません。",
                  status: :see_other
    end
  end
end
