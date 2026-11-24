class Avo::Resources::Reply < Avo::BaseResource
  def fields
    field :id, as: :id, link_to_record: true
    field :question, as: :belongs_to
    field :user, as: :belongs_to
    field :body, as: :lexxy
  end
end
