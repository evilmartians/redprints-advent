class Avo::Actions::InviteUser < Avo::BaseAction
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
