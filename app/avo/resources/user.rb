class Avo::Resources::User < Avo::BaseResource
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
    action Avo::Actions::InviteUser
    action Avo::Actions::ImpersonateUser
  end
end
