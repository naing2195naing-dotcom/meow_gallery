class CommentsController < ApplicationController
  before_action :ensure_normal_user
  before_action :set_post

  def create
    @comment = @post.comments.build(comment_params)
    @comment.user = Current.user

    if @comment.save
      redirect_to post_path(@post),
                  notice: "コメントを投稿しました。",
                  status: :see_other
    else
      redirect_to post_path(@post),
                  alert: @comment.errors.full_messages.join("、"),
                  status: :see_other
    end
  end

  def destroy
    @comment = @post.comments.find(params[:id])

    unless @comment.user == Current.user
      redirect_to post_path(@post),
                  alert: "他のユーザーのコメントは削除できません。",
                  status: :see_other
      return
    end

    @comment.destroy!

    redirect_to post_path(@post),
                notice: "コメントを削除しました。",
                status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end

  def ensure_normal_user
    if Current.user.guest?
      redirect_to posts_path,
                  alert: "ゲストユーザーは閲覧のみ可能です。",
                  status: :see_other
    end
  end
end
