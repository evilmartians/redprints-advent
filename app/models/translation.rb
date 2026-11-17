# A translation of a Localizable record into one locale.
# `fields` holds the translated attributes: {"title" => "...", "body" => "..."}
class Translation
  include StoreModel::Model

  attribute :locale, :string
  attribute :fields, default: -> { {} }

  validates :locale, presence: true
end
