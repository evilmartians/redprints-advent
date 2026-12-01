class CommentsController < ApplicationController
  def index
    @reply = Reply.active.find(params[:reply_id])
    author = {user: {avatar_attachment: :blob}}
    @comments = @reply.comments.includes(:rich_text_body, author, reactions: author)
  end

  def create
    @reply = Reply.active.find(params[:reply_id])
    form = Comments::CreateForm.with(reply: @reply, user: current_user, locale: current_ui.content_locale).from(params.require(:comment))

    if form.save
      @comment = form.comment
      @reply.reload
    else
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(@reply, :new_comment),
        partial: "comments/form",
        locals: {comment: form}
      ), status: :unprocessable_content
    end
  end

  def update
    @comment = current_user.comments.find(params[:id])

    unless @comment.update(comment_params)
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(@comment, :form),
        partial: "comments/form",
        locals: {comment: @comment}
      ), status: :unprocessable_content
    end
  end

  def destroy
    @comment = current_user.comments.find(params[:id])
    @comment.destroy!
    @reply = @comment.reply.reload

    flash.now[:notice] = t(".deleted")
  end

  private

  def comment_params
    params.expect(comment: [:body])
  end
end
