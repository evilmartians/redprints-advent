class CommentsController < ApplicationController
  after_action :broadcast_refresh, only: :destroy

  def index
    @reply = Reply.active.find(params[:reply_id])
    author = {user: {avatar_attachment: :blob}}
    @comments = @reply.comments.includes(:rich_text_body, author, reactions: author)
  end

  def create
    @reply = Reply.active.find(params[:reply_id])
    form = Comments::CreateForm.with(reply: @reply, user: current_user).from(params.require(:comment))

    if form.save
      @comment = form.comment
      @reply.reload
    else
      render turbo_stream: turbo_stream.update(
        helpers.dom_id(@reply, :new_comment_form),
        partial: "comments/form",
        locals: {comment: form}
      ), status: :unprocessable_content
    end
  end

  def update
    @comment = current_user.comments.find(params[:id])

    form = Comments::UpdateForm.with(comment: @comment).from(params.require(:comment))

    unless form.save
      render turbo_stream: turbo_stream.update(
        helpers.dom_id(@comment, :edit_form),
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

  def broadcast_refresh
    reply = @comment.reply.reload

    AnyCable::Rails.broadcasting_to_others do
      AnyCable.broadcast_adapter.batching do
        Turbo::StreamsChannel.broadcast_action_to(reply, :comments, action: :refresh_frame, target: helpers.dom_id(reply, :comments))
        Turbo::StreamsChannel.broadcast_update_to(reply.question, :live, target: helpers.dom_id(reply, :comments_label), partial: "comments/label", locals: {count: reply.comments_count, commenters: reply.latest_commenters})
      end
    end
  end
end
