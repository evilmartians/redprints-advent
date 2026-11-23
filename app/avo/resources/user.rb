class Avo::Resources::User < Avo::BaseResource
  class InviteAction < Avo::BaseAction
    self.name = "Invite user"
    self.standalone = true
    self.visible = -> { view.index? }
    self.message = -> { "Sends an invitation link (valid for #{AppConfig.invitation_ttl} days). The user is created after they open the link and enter their name." }

    def fields
      field :email, as: :text, required: true
    end

    def handle(fields:, **)
      email = User.normalize_value_for(:email, fields[:email])

      return error("Enter an email") if email.blank?
      return error("A user with this email exists") if User.exists?(email:)

      token = Auth::InvitationToken.generate(email)
      UserMailer.with(email:).invitation(token).deliver_later

      succeed "Invitation sent to #{email}"
    end
  end

  class ImpersonateAction < Avo::BaseAction
    self.name = "Impersonate"
    self.confirmation = false
    self.visible = -> { view.show? }

    def handle(query:, **)
      redirect_to main_app.impersonate_path(id: query.first.signed_id(purpose: :impersonate, expires_in: 1.minute))
    end
  end

  self.icon = "tabler/outline/users"

  def fields
    field :id, as: :id
    field :avatar, as: :file, is_image: true, is_avatar: true
    field :email, as: :text, link_to_record: true
    field :name, as: :text
    field :admin, as: :boolean
    field :replies, as: :has_many
  end

  def actions
    action InviteAction
    action ImpersonateAction
  end
end
