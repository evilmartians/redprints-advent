# Advent Development Guidelines

This is an **advent calendar** app: each day of December opens a question, and users reply, comment, and react. The app is a redprint (a template app): a custom version changes the theme, the config, and the customizable components.

Stack: Rails 8.2, Ruby 4, SQLite, Hotwire (Turbo + Stimulus), import maps + Propshaft, ERB with Herb and ReActionView, plain CSS, Avo 4 (admin), Kamal (deploy).

## Commands

Run the commands from the project root. For the Docker setup (dip, and how agents run in the container), see [.dockerdev/README.md](.dockerdev/README.md).

- **Set up**: `bin/setup`
- **Run the server**: `bin/rails s` (http://localhost:3000). In development, Solid Queue (jobs and recurring tasks) runs inside Puma in async mode (only if Puma runs in a single mode).
- **Run tests**: `bundle exec rspec`; one file or example: `bundle exec rspec spec/path/to/file_spec.rb:LINE_NUMBER`
- **Check previews**: `bin/rails lookbook:spec` (the specs in `lookbook/spec`; a smoke spec renders every Lookbook preview)
- **Lint Ruby**: `bin/rubocop` (`-A` for autofix)
- **Lint templates**: `bin/bun herb-lint` (one file: `bin/bun herb-lint app/views/path/to/file.html.erb`)
- **Check architecture**: `bundle exec archspec check`

Lefthook runs RuboCop and herb-lint on `pre-commit`, and archspec on `pre-push`. CI runs all of them. In Claude Code, a `Stop` hook (`.claude/hooks/lefthook.sh`) runs the Lefthook checks when you finish; fix the problems that it reports. Do not skip the hooks with `--no-verify`.

## Dev URLs

- App: http://localhost:3000. Sign in with "Developer Login" and any email (the seeds have `carol@example.com`, an admin).
- Avo admin: `/admin` (admins only)
- Email inbox (letter_opener_web): `/dev/letters`
- Jobs (Mission Control, admins only): `/dev/jobs`
- Lookbook (UI previews): `/dev/lookbook`

## Architecture principles

The app follows layered architecture (see *Layered Design for Ruby on Rails Applications* and the `layered-rails` skill). Data flows top-down: **Presentation → Application → Domain → Infrastructure**. Lower layers never depend on higher ones. `Archspec.rb` defines the layers, and `archspec check` enforces them:

| Layer | Folders |
|---|---|
| Presentation | `app/controllers`, `app/helpers`, `app/avo`, `app/components` (Avo field components), `app/jobs` |
| Application | `app/forms`, `app/mailers` |
| Domain | `app/models`, `config/configs` |
| Infrastructure | `app/lib` |

**Where to put new code:**

| Kind of work | Goes in | Example |
|---|---|---|
| Business logic on one model | A method on the model | `Question.december` |
| Shared model behavior | A model concern, named `-able` | `Localizable` |
| Shared controller behavior | A controller concern, named `-ed` | `Personalized` |
| A value object stored in a JSON column | A StoreModel class under the model namespace | `User::UISettings` |
| Code that is not a model (data lookups, wrappers) | `app/lib/`, with a general name | `CLDRLite` |
| Static reference data | A YAML file in `config/` | `config/cldr.yml` |
| Typed config | An `ApplicationConfig` subclass in `config/configs/` | `AppConfig` |
| A write that is more than one model update (sign-in, registration) | An `ApplicationForm` subclass in `app/forms/` | `Auth::OAuthForm` |

**Anti-patterns to avoid:**

- Models do not read `Current` and do not get the `request` or `params`. The controller extracts plain values from the request and passes them as explicit arguments (`User::UISettings.from_locale(locale)`, `question.localized_title(current_ui.content_locale)`).
- Do not put business logic in controllers. Controllers are HTTP glue.
- Do not invent methods on existing classes when Rails has a convention for it (attribute defaults, `normalizes`, model validations, `find_or_create_by`). Inline a private method that only one caller uses.
- A form object does one operation and follows the reference form objects (MA, CFP, anycable-saaqs). It does not answer questions for controllers (no `registered?`) and does not switch between operations (no `connecting?`). A different operation gets its own form or its own controller action, or a plain model call when one model update is enough (connect an OAuth account: `current_user.oauth_providers.find_or_create_by`).
- Models keep data, not presentation. Store raw values (for example, a day number, not a day name).
- Fix an archspec violation in the code. Do not suppress it.

## High-level architecture

**Questions and replies.** A `Question` has a title, a rich text body (Action Text, Lexxy; no attachments), a cover, and a publish date in December of the advent year (`AppConfig.advent_year`, `advent_days`). A question is visible when it is `active`: `Question::PublishJob` (a recurring task in `config/recurring.yml`) activates the questions of the day at midnight in `AppConfig.time_zone`; admins can open inactive questions and publish one at once (the Avo action "Publish now"). A `Reply` belongs to a question and a user. `Question.december` returns the questions of the advent year.

**Localization.** There are two kinds of locales:

- **Content locales** (`AppConfig.content_locales`): the languages of questions, replies, and their translations. The first one is the default. The `Localizable` concern (`translates`, `localized_<field>(locale)`) keeps the original text in the model attributes and the translations in a `translations` JSON column (`Translation`). A rich text attribute keeps its translations as HTML: read it with `localized_rich_text(:body, locale)`, which returns `ActionText::Content` (or the original rich text). Always pass the locale explicitly.
- **UI locales**: Rails I18n and the files in `config/locales`.

**User settings.** `User#ui_settings` (`User::UISettings`) keeps the content locale and the first day of the week (`Date#wday`). The `Personalized` concern gives views the `current_ui` helper: the settings of the current user, or, for guests, the settings from the `Accept-Language` header (`http_accept_language`, `CLDRLite.week_start_for`). A new user gets the settings from the request. The attribute defaults of `User::UISettings` fill the missing values (the content locale default is `AppConfig.default_content_locale`).

**Authentication.** The `Authenticated` concern requires a login for every page; auth controllers call `skip_authentication`. The session is a signed `session_token` cookie with `User#auth_token`. Users sign in with:

- OAuth (GitHub, Google; each one is on only when its config has credentials) and the developer login outside production. `AppConfig.oauth_registration` sets who can create an account via OAuth.
- Magic links (`Auth::MagicLink`), for existing users.
- Invitations (`Auth::InvitationToken`, the Avo action "Invite user"): the token has the email; the user is created when they enter their name. When an account with the email exists, the link goes to the sign-in page.

A logged-in user can connect and disconnect OAuth accounts on the profile page, also with another email. The Connect button starts OmniAuth with `intent=connect`; a route constraint on `omniauth.params` sends that callback to `Profiles::OAuthProvidersController#create` (one callback URL for each provider).

**Configuration.** `anyway_config` classes live in `config/configs/`. `AppConfig` (`config/app.yml`) has the app name (`AppConfig.app_name`, not I18n), the time zone (`config.time_zone` comes from it), the host and port of the app (`config/application.rb` makes the default URL options and the asset host from them; port 443 means HTTPS), the advent year, the number of days (24 or 31), and the content locales. Read config classes, not `ENV[...]`.

**Emails.** Mailer templates are in `app/views/mailers/` (`ApplicationMailer` adds this path). A template sets `content_for :title` and `:content`; the mailer layout adds the frame. The styles are `app/views/mailers/email.css`: plain CSS with values from the design tokens, which the layout puts into a `<style>` block and Premailer inlines at delivery. Read `app/views/mailers/email.css.spec.md` before you change `email.css` or a mailer template; the Herb rules `email-css-stylesheet` and `email-css-classes` check them. `config/application.rb` sets the mailer defaults from `MailerConfig` (`from`, `reply_to`) and switches the delivery to SMTP when `SMTPConfig` (credentials `smtp.*`) has an address; `development.rb` and `test.rb` override the delivery method. To test the delivery: `bin/rails "checks:send_email[you@example.com]"`.

**Admin.** Avo resources and custom fields are in `app/avo/`; actions are nested classes in their resources (`Avo::Resources::User::InviteAction`), as in the reference apps, and trivial actions get no specs; the components of custom fields are in `app/components/avo/fields/`. Avo is mounted at `/admin`. Rich text fields use `as: :lexxy` (`avo-lexxy_field`). The `as: :translations` field edits the translations of a `Localizable` record: a block for each content locale with the translatable attributes (a Lexxy editor for rich text); the index shows the locales as badges. A link to the app page is a computed field ("View in the app"), not an action. Admins can impersonate users (`pretender`, the Avo action "Impersonate"): `current_user` is the impersonated user, `true_user` is the admin; a banner shows a "Stop" link. Avo itself always uses the real user.

## UI and CSS

Read [STYLE.md](STYLE.md) before you change a template or a stylesheet. Short version:

- Plain CSS in cascade layers. `theme.css` has the brand knobs, `tokens.css` derives the design tokens from them. Colors use OKLCH.
- A template keeps its styles in a `<style scoped>` block, in `@layer components`.
- Component CSS has no absolute values: use semantic tokens (`--icon-md`, `--avatar-sm`).
- Every partial declares strict locals, also `<%# locals: () -%>` when it takes none.
- No `capture`: extract reusable markup into a partial (`shared/`). Do not make a helper for logic that only one template uses.
- Icons: the `svg` helper of `avo-icons` (Tabler set).

**Previews.** Lookbook previews live in `lookbook/previews/`, in the folder of the partial (`users/avatar_preview.rb` for `users/_avatar`). A preview class (`ApplicationViewComponentPreview`) has one method for each state, grouped with `# @!group`; each method calls `render_with(...)`, and the `<name>_preview/default.html.erb` template renders the partial with these locals. Build the records in memory with the helpers of `ApplicationViewComponentPreview` (`build_user`, `build_question`, `build_reply`); do not read the development database. Email previews inherit `ApplicationMailerPreview` (`render_email`). The core styles (buttons, form controls, design tokens) have previews in `lookbook/previews/core/`, with one template for each scenario (`core/buttons_preview/variants.html.erb`); the tokens previews read the token names from `tokens.css`. When you add a global class or a token group, update these previews. When you add a partial or a new state of it, add or update its preview, and run `bin/rails lookbook:spec`. The "theme" display option in Lookbook switches light and dark.

Custom herb-lint rules in `.herb/rules/` enforce STYLE.md. When you change the UI/CSS model (a new token group, a new pattern), update STYLE.md.

**Customizable components.** A customizable or optional component (`theme.css`, `shared/_logo`, `layouts/_decorations`; the icon files `public/icon.svg` and `public/icon.png`, made from the logo mark) keeps everything about it in one place (markup, styles, logic), so that a custom version of the app can replace it easily. Do not couple it to other templates.

## Code style

- [Standard Ruby](https://github.com/standardrb/standard) via RuboCop (`.rubocop.yml`, `.rubocop/`).
- Do not add `# frozen_string_literal: true`: Bootsnap freezes string literals in app code (`config/bootsnap.rb`).
- Do not add code comments unless the user asks for them. Exception: a short note on the source of external data (for example, the CLDR note in `CLDRLite`). Comments in `theme.css` are fine.
- Prefer explicit over implicit code. Follow the Rails conventions.

## RSpec tests styleguide

- Use `describe`, not `RSpec.describe`. Do not add type tags.
- Use FactoryBot factories (`spec/factories/`). Prefer `let_it_be` over `let!` when you create records.
- Do not add pending examples.
- A spec other than a request spec has the class under test as the top-level `describe` argument and groups examples by method name (`describe ".december"`, `describe "#localized_title"`).
- Request specs use the path as the top-level `describe` argument (`describe "/questions"`), and one `describe` for each action (`describe "GET /"`). A shared context signs in `user` for each request spec; tag a spec with `:noauth` to run it as a guest.
  - `let(:request)` is always the request under test. The subject is the response: use `is_expected` and `expect { request }`.
  - Put the query params in `let(:params)`. A context or an example changes them (`params[:filter] = "active"`, `specify "?filter=active"`).
  - For a request with a payload, put the form fields in `let(:form_params)`, and wrap them in `let(:params) { {cable: form_params} }`. A context or an example changes `form_params`.

  ```ruby
  describe "POST /" do
    let(:form_params) { {name: "My Cable"} }
    let(:params) { {cable: form_params} }

    let(:request) { post "/cables", params: }

    specify do
      expect { request }.to change(user.cables, :count).by(1)
      is_expected.to have_http_status(:created)
    end

    specify "without name" do
      form_params[:name] = ""

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
  ```

- System specs (`require "system_helper"`, Cuprite) run only when you give their path: `bundle exec rspec spec/system`. Keep them as high-level as possible: start a flow from the user action (for example, call the Avo action, not the mailer). Do not test Avo itself in the browser. Use `sign_in_as(user)` to skip the sign-in steps.
- Specs for a controller concern are controller specs of the class that includes it, with an anonymous controller that renders plain text or JSON (see `spec/controllers/application_controller_spec.rb`).
- Specs for a model concern use `with_model` (see `spec/models/concerns/localizable_spec.rb`).
- To test another config value, use `around { |ex| AppConfig.with(advent_days: 24, &ex) }`. Do not add custom spec helpers for config.

## Docs style

- ASD-STE100 Simplified Technical English + NN/g readability.
- Keep temporary and personal documents in `*.local.md` files (git-ignored). Use another location only when the user tells you to.
