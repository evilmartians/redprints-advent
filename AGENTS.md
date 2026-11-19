# Advent Development Guidelines

This is an **advent calendar** app: each day of December opens a question, and users reply, comment, and react. The app is a redprint (a template app): a custom version changes the theme, the config, and the customizable components.

Stack: Rails 8.2, Ruby 4, SQLite, Hotwire (Turbo + Stimulus), import maps + Propshaft, ERB with Herb and ReActionView, plain CSS, Avo 4 (admin), Kamal (deploy).

## Commands

Run the commands from the project root. For the Docker setup (dip, and how agents run in the container), see [.dockerdev/README.md](.dockerdev/README.md).

- **Set up**: `bin/setup`
- **Run the server**: `bin/rails s` (http://localhost:3000)
- **Run tests**: `bundle exec rspec`; one file or example: `bundle exec rspec spec/path/to/file_spec.rb:LINE_NUMBER`
- **Lint Ruby**: `bin/rubocop` (`-A` for autofix)
- **Lint templates**: `bin/bun herb-lint` (one file: `bin/bun herb-lint app/views/path/to/file.html.erb`)
- **Check architecture**: `bundle exec archspec check`

Lefthook runs RuboCop and herb-lint on `pre-commit`, and archspec on `pre-push`. CI runs all of them. In Claude Code, a `Stop` hook (`.claude/hooks/lefthook.sh`) runs the Lefthook checks when you finish; fix the problems that it reports. Do not skip the hooks with `--no-verify`.

## Dev URLs

- App: http://localhost:3000
- Avo admin: `/admin`

## Architecture principles

The app follows layered architecture (see *Layered Design for Ruby on Rails Applications* and the `layered-rails` skill). Data flows top-down: **Presentation → Application → Domain → Infrastructure**. Lower layers never depend on higher ones. `Archspec.rb` defines the layers, and `archspec check` enforces them:

| Layer | Folders |
|---|---|
| Presentation | `app/controllers`, `app/helpers`, `app/avo`, `app/jobs` |
| Application | `app/mailers` |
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

**Anti-patterns to avoid:**

- Models do not read `Current` and do not get the `request` or `params`. The controller extracts plain values from the request and passes them as explicit arguments (`User::UISettings.from_locale(locale)`, `question.localized_title(current_ui.content_locale)`).
- Do not put business logic in controllers. Controllers are HTTP glue.
- Models keep data, not presentation. Store raw values (for example, a day number, not a day name).
- Fix an archspec violation in the code. Do not suppress it.

## High-level architecture

**Questions and replies.** A `Question` has a publish date in December. A `Reply` belongs to a question and a user. `Question.december` returns the questions of the advent year.

**Localization.** There are two kinds of locales:

- **Content locales** (`AppConfig.content_locales`): the languages of questions, replies, and their translations. The first one is the default. The `Localizable` concern (`translates`, `localized_<field>(locale)`) keeps the original text in the model attributes and the translations in a `translations` JSON column (`Translation`). Always pass the locale explicitly.
- **UI locales**: Rails I18n and the files in `config/locales`.

**User settings.** `User#ui_settings` (`User::UISettings`) keeps the content locale and the first day of the week (`Date#wday`). The `Personalized` concern gives views the `current_ui` helper, with defaults from the `Accept-Language` header (`http_accept_language`, `CLDRLite.week_start_for`).

**Configuration.** `anyway_config` classes live in `config/configs/`. `AppConfig` (`config/app.yml`) has the advent year, the number of days (24 or 31), and the content locales. Read config classes, not `ENV[...]`.

**Admin.** Avo resources are in `app/avo/`. Avo is mounted at `/admin`.

## UI and CSS

Read [STYLE.md](STYLE.md) before you change a template or a stylesheet. Short version:

- Plain CSS in cascade layers. `theme.css` has the brand knobs, `tokens.css` derives the design tokens from them. Colors use OKLCH.
- A template keeps its styles in a `<style scoped>` block, in `@layer components`.
- Component CSS has no absolute values: use semantic tokens (`--icon-md`, `--avatar-sm`).
- Every partial declares strict locals, also `<%# locals: () -%>` when it takes none.
- No `capture`: extract reusable markup into a partial (`shared/`). Do not make a helper for logic that only one template uses.
- Icons: the `svg` helper of `avo-icons` (Tabler set).

Custom herb-lint rules in `.herb/rules/` enforce STYLE.md. When you change the UI/CSS model (a new token group, a new pattern), update STYLE.md.

**Customizable components.** A customizable or optional component (`theme.css`, `shared/_logo`, `layouts/_decorations`) keeps everything about it in one place (markup, styles, logic), so that a custom version of the app can replace it easily. Do not couple it to other templates.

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
- Request specs use the path as the top-level `describe` argument (`describe "/questions"`).
- Specs for a controller concern are controller specs of the class that includes it, with an anonymous controller that renders plain text or JSON (see `spec/controllers/application_controller_spec.rb`).
- Specs for a model concern use `with_model` (see `spec/models/concerns/localizable_spec.rb`).
- To test another config value, use `around { |ex| AppConfig.with(advent_days: 24, &ex) }`. Do not add custom spec helpers for config.

## Docs style

- ASD-STE100 Simplified Technical English + NN/g readability.
- Keep temporary and personal documents in `*.local.md` files (git-ignored). Use another location only when the user tells you to.
