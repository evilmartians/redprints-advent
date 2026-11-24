class Question::UserVisit < ApplicationRecord
  belongs_to :question
  belongs_to :user
end
