class Question::WithUserQuery < ApplicationQuery
  def resolve(user)
    relation
      .select(
        "questions.*",
        "replies.id IS NOT NULL AS answered",
        "question_user_visits.id IS NOT NULL AS seen"
      )
      .joins(Question.sanitize_sql_array(["LEFT OUTER JOIN replies ON replies.question_id = questions.id AND replies.user_id = ?", user.id]))
      .joins(Question.sanitize_sql_array([<<~SQL, user.id]))
        LEFT OUTER JOIN question_user_visits
          ON question_user_visits.question_id = questions.id
            AND question_user_visits.user_id = ?
            AND COALESCE(questions.last_reply_at, questions.created_at) < question_user_visits.updated_at
      SQL
  end
end
