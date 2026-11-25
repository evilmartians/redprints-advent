class Reply::LatestQuery < ApplicationQuery
  def resolve(limit)
    replies = Reply.arel_table
    window = Arel::Nodes::Window.new.partition(replies[:question_id]).order(replies[:created_at].desc, replies[:id].desc)
    ranked = Reply.unscoped.select(:id, Arel::Nodes::NamedFunction.new("ROW_NUMBER", []).over(window).as("position"))

    relation
      .where(id: Reply.unscoped.from(ranked, :replies).where(replies[:position].lteq(limit)).select(:id))
      .order(created_at: :desc, id: :desc)
  end
end
