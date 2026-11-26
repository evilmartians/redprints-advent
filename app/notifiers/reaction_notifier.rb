class ReactionNotifier < ApplicationNotifier
  recipients { record.reactable.user }
end
