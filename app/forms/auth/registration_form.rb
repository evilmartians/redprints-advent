module Auth
  class RegistrationForm < ApplicationForm
    self.model_name = "Auth::Registration"

    attribute :token
    attribute :email
    attribute :name
    attribute :ui_settings, default: proc { {} }

    validates :email, :name, presence: true

    def submit!
      User.create!(email:, name:, ui_settings:)
    end
  end
end
