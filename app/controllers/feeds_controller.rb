class FeedsController < ApplicationController
  def show
    params.delete(:page) unless turbo_frame_request?

    replies = Reply.active.merge(Question.december)
      .with_rich_text_body_and_embeds
      .preload(:question, user: {avatar_attachment: :blob})

    set_page_and_extract_portion_from replies, ordered_by: {created_at: :desc, id: :desc}

    if turbo_frame_request?
      return head :bad_request unless turbo_frame_request_id == "feed_#{params.expect(:page)}"

      render :earlier
    end
  end
end
