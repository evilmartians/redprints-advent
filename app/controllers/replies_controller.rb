class RepliesController < ApplicationController
  def create
    question = Question.active.find(params[:question_id])
    reply = question.replies.build(reply_params.merge(
      user: current_user,
      original_locale: current_ui.content_locale
    ))

    if reply.save
      redirect_to question_path(question)
    else
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(reply, :form),
        partial: "replies/form",
        locals: {reply:}
      ), status: :unprocessable_content
    end
  end

  def update
    reply = current_user.replies.find(params[:id])
    question = reply.question

    if reply.update(reply_params)
      redirect_to question_path(question)
    else
      render turbo_stream: turbo_stream.replace(
        helpers.dom_id(reply, :form),
        partial: "replies/form",
        locals: {reply:}
      ), status: :unprocessable_content
    end
  end

  def destroy
    reply = current_user.replies.find(params[:id])
    reply.destroy!

    redirect_to question_path(reply.question), notice: t(".deleted"), status: :see_other
  end

  private

  def reply_params
    params.expect(reply: [:body])
  end
end
