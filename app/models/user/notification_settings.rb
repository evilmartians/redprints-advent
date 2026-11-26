class User::NotificationSettings
  NO_QUESTIONS = 1
  NO_REACTIONS = 1 << 1

  class << self
    def bits_from_hash(input)
      base = 0
      base += NO_QUESTIONS if ActiveModel::Type::Boolean.new.cast(input["no_questions"])
      base += NO_REACTIONS if ActiveModel::Type::Boolean.new.cast(input["no_reactions"])
      base
    end
  end

  private attr_reader :val
  def initialize(value) = @val = value

  def no_questions? = (val & NO_QUESTIONS == NO_QUESTIONS)

  def no_reactions? = (val & NO_REACTIONS == NO_REACTIONS)
end
