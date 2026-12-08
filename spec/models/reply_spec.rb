require "rails_helper"

describe Reply do
  let_it_be(:question) { create(:question) }

  specify "question counter_cache" do
    expect { create(:reply, question:) }.to change { question.reload.replies_count }.by(1)
  end

  specify "ensures user uniqueness" do
    user = create(:user)

    create(:reply, question:, user:)

    expect { create(:reply, question:, user:) }.to raise_error(ActiveRecord::RecordInvalid)
    expect { build(:reply, question:, user:).save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)

    another_question = create(:question)

    expect(build(:reply, question: another_question, user:)).to be_valid
  end

  describe "#save" do
    it "sets the last reply time and marks the question as seen by the author" do
      reply = build(:reply, question:)

      expect { reply.save! }.to change { question.reload.last_reply_at }

      expect(Question.with_user_info(reply.user).find(question.id).seen).to be(true)
    end
  end

  describe "#destroy" do
    it "resets the last reply time to the latest remaining reply" do
      first = create(:reply, question:)
      travel 1.minute
      last = create(:reply, question:)

      expect { last.destroy! }.to change { question.reload.last_reply_at }.to(first.created_at)
      expect { first.destroy! }.to change { question.reload.last_reply_at }.to(nil)
    end

    it "deletes the notifications about its reactions" do
      reply = create(:reply, question:)
      deliver(:reaction, reactable: reply)

      expect { reply.destroy! }.to change(Noticed::Notification, :count).to(0)
    end
  end

  describe "#latest_commenters" do
    let_it_be(:reply) { create(:reply, question:) }
    let_it_be(:alice) { create(:user) }
    let_it_be(:bob) { create(:user) }
    let_it_be(:carol) { create(:user) }
    let_it_be(:dave) { create(:user) }

    before_all do
      [alice, bob, alice, carol, dave].each.with_index do |user, minutes|
        create(:comment, reply:, user:, created_at: Time.zone.local(AppConfig.advent_year, 12, 1, 12, minutes))
      end
    end

    it "returns the authors of the last comments, each one once, the most recent last" do
      expect(reply.latest_commenters).to eq([alice, carol, dave])
      expect(reply.latest_commenters(2)).to eq([carol, dave])
    end

    it "returns the same commenters when they are preloaded" do
      preloaded = Reply.includes(:commenters).find(reply.id)

      expect(preloaded.latest_commenters).to eq([alice, carol, dave])
    end

    it "is empty without comments" do
      expect(create(:reply, question:).latest_commenters).to be_empty
    end
  end

  describe "#subscribe" do
    let_it_be(:reply) { create(:reply) }
    let_it_be(:user) { create(:user) }

    specify do
      expect { reply.subscribe(user) }.to change(reply.subscriptions.active.where(user:), :count).by(1)
    end

    specify "subscribes several users at once" do
      other = create(:user)

      expect { reply.subscribe(user, other, user) }.to change(reply.subscriptions.active, :count).by(2)
    end

    specify "keeps a subscription that is off" do
      subscription = create(:subscription, reply:, user:, active: false)

      expect { reply.subscribe(user) }.not_to change { subscription.reload.active }
    end

    specify "turns on a subscription that is off with force" do
      subscription = create(:subscription, reply:, user:, active: false)

      expect { reply.subscribe(user, force: true) }.to change { subscription.reload.active }.to(true)
    end
  end

  describe "#unsubscribe" do
    let_it_be(:reply) { create(:reply) }
    let_it_be(:user) { create(:user) }

    specify do
      subscription = create(:subscription, reply:, user:)

      expect { reply.unsubscribe(user) }.to change { subscription.reload.active }.to(false)
    end

    specify "without a subscription" do
      expect { reply.unsubscribe(user) }.to change(reply.subscriptions.where(user:, active: false), :count).by(1)
    end
  end
end
