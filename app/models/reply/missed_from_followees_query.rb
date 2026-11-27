class Reply::MissedFromFolloweesQuery < ApplicationQuery
  def resolve(user, since:)
    visits = Question::UserVisit.arel_table
    replies = Reply.arel_table
    seen = visits[:question_id].eq(replies[:question_id])
      .and(visits[:user_id].eq(user.id))
      .and(visits[:updated_at].gteq(replies[:created_at]))

    relation
      .active
      .where(user_id: user.follows.select(:followee_id), created_at: since..)
      .where.not(Question::UserVisit.where(seen).arel.exists)
  end
end
