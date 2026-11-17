class Avo::Resources::User < Avo::BaseResource
  self.icon = "tabler/outline/users"

  def fields
    field :id, as: :id
    field :email, as: :text, link_to_record: true
    field :name, as: :text
    field :replies, as: :has_many
  end
end
