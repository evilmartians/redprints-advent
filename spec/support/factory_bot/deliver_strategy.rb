# `deliver(:reaction, reactable:)` creates a record and delivers its notifier (the `notifiable` trait)
class DeliverStrategy
  def initialize
    @create = FactoryBot.strategy_by_name(:create).new
  end

  def association(runner) = runner.run(:create)

  def result(evaluation)
    record = @create.result(evaluation)
    evaluation.notify(:after_deliver, record)
    record.noticed_events.last
  end

  def to_sym = :deliver
end

FactoryBot.register_strategy(:deliver, DeliverStrategy)
