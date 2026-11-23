class Avo::Actions::ImpersonateUser < Avo::BaseAction
  self.name = "Impersonate"
  self.confirmation = false
  self.visible = -> { view.show? }

  def handle(query:, **)
    redirect_to main_app.impersonate_path(id: query.first.signed_id(purpose: :impersonate, expires_in: 1.minute))
  end
end
