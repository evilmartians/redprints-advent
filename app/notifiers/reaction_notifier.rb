class ReactionNotifier < ApplicationNotifier
  recipients { [record.reactable.user].reject { it.notification_settings.no_reactions? } }

  notification_methods do
    def target = record.reactable

    def question = target.question
  end
end
