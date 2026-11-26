class CommentsController < ApplicationController
  def create
    reply = Reply.active.find(params[:reply_id])
    form = Comments::CreateForm.with(reply:, user: current_user, locale: current_ui.content_locale).from(params.require(:comment))

    if form.save
      redirect_to question_path(reply.question_id)
    else
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(reply, :new_comment),
        partial: "comments/form",
        locals: {comment: form}
      ), status: :unprocessable_content
    end
  end

  def update
    comment = current_user.comments.find(params[:id])

    if comment.update(comment_params)
      redirect_to question_path(comment.question)
    else
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(comment, :form),
        partial: "comments/form",
        locals: {comment:}
      ), status: :unprocessable_content
    end
  end

  def destroy
    comment = current_user.comments.find(params[:id])
    comment.destroy!

    redirect_to question_path(comment.question), notice: t(".deleted"), status: :see_other
  end

  private

  def comment_params
    params.expect(comment: [:body])
  end
end
