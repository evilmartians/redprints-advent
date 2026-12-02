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
    field :nickname, as: :text
    field :profile, as: :text, as_html: true, only_on: :display do
      link_to "View profile", main_app.person_path(record.nickname), target: "_blank", rel: "noopener"
    end
    field :admin, as: :boolean

    field :content_locale, as: :select, for_attribute: :ui_settings,
      options: -> { AppConfig.content_locales.index_by { CLDRLite.language_name(it) } },
      include_blank: "Same as the UI language",
      format_display_using: -> { value.content_locale },
      format_form_using: -> { value.attributes["content_locale"] },
      update_using: -> { record.ui_settings.tap { it.content_locale = value.presence } }
    field :ui_locale, as: :select, name: "UI locale", for_attribute: :ui_settings, only_on: %i[show edit],
      options: -> { I18n.available_locales.map(&:to_s).index_by { CLDRLite.language_name(it) } },
      format_using: -> { value.ui_locale },
      update_using: -> { record.ui_settings.tap { it.ui_locale = value } }
    field :week_start, as: :select, for_attribute: :ui_settings, only_on: %i[show edit],
      options: -> { User::UISettings::WEEK_START_DAYS.index_by { Date::DAYNAMES[it] } },
      format_using: -> { value.week_start },
      update_using: -> { record.ui_settings.tap { it.week_start = value } }
    field :time_zone, as: :select, for_attribute: :ui_settings, only_on: %i[show edit],
      options: -> {
        zones = ActiveSupport::TimeZone.all.uniq { it.tzinfo.name }.to_h { [it.to_s, it.tzinfo.name] }
        stored = record.ui_settings.time_zone
        (stored.blank? || zones.value?(stored)) ? zones : zones.merge(ActiveSupport::TimeZone[stored].to_s => stored)
      },
      include_blank: "Automatic (the browser zone)",
      format_using: -> { value.time_zone },
      update_using: -> { record.ui_settings.tap { it.time_zone = value.presence } }
    field :auto_translate_content, as: :boolean, for_attribute: :ui_settings, only_on: %i[show edit],
      format_using: -> { value.auto_translate_content },
      update_using: -> { record.ui_settings.tap { it.auto_translate_content = value } }

    field :replies, as: :has_many
  end

  def actions
    action InviteAction
    action ImpersonateAction
  end
end
