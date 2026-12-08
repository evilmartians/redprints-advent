class User::NotificationSettings
  NO_QUESTIONS = 1
  NO_REACTIONS = 1 << 1
  NO_DIGEST = 1 << 2
  COMMENT_EMAILS = 1 << 3

  class << self
    def bits_from_hash(input)
      base = 0
      base += NO_QUESTIONS if ActiveModel::Type::Boolean.new.cast(input["no_questions"])
      base += NO_REACTIONS if ActiveModel::Type::Boolean.new.cast(input["no_reactions"])
      base += NO_DIGEST if ActiveModel::Type::Boolean.new.cast(input["no_digest"])
      base += COMMENT_EMAILS if ActiveModel::Type::Boolean.new.cast(input["comment_emails"])
      base
    end
  end

  private attr_reader :val
  def initialize(value) = @val = value

  def no_questions? = (val & NO_QUESTIONS == NO_QUESTIONS)

  def no_reactions? = (val & NO_REACTIONS == NO_REACTIONS)

  def no_digest? = (val & NO_DIGEST == NO_DIGEST)

  def comment_emails? = (val & COMMENT_EMAILS == COMMENT_EMAILS)
end
