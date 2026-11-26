class ReactionNotifier < ApplicationNotifier
  recipients { [record.reactable.user].reject { it.notification_settings.no_reactions? } }
end
