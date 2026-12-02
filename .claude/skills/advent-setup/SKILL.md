---
name: advent-setup
description: Turn the Advent redprint into a custom app and verify it. Use when the user wants to set up, customize, rebrand, configure, or prepare for deployment their own advent calendar from this redprint ("set up my advent", "make it ours", "customize the app", "rebrand", "configure for production"), or to check that a custom installation is complete and correct.
---

# Advent setup

This skill turns the redprint into the user's app, step by step, and checks the result. Work interactively: the user makes the decisions, you do the edits and the checks.

Read these files first: `AGENTS.md` (architecture and rules), `docs/setup.md` (the human version of this guide), `docs/production.md` (the deployment checklist), `STYLE.md` (before any template or CSS change).

## How to work

- **Ask, then act.** At the start of each phase, ask the questions of that phase with AskUserQuestion. Give the current value and a recommended option. Do not guess brand names, domains, or texts.
- **One phase at a time.** Finish a phase, show what changed, and run its checks before the next one. The user can skip a phase or come back to it.
- **Keep a log.** Write the decisions and the open items to `SETUP.local.md` (git-ignored): the phase, the answers, the changed files, what is left. Read it first when the user comes back.
- **Follow the project rules.** Use the config classes (`config/configs/`), not `ENV`. Add each UI string to every locale file. Run the checks of AGENTS.md ("Reviewing a change"). Do not commit; the user commits.
- **Secrets.** Never write secrets into files that git tracks. Tell the user which credential keys or env variables to set (`bin/rails credentials:edit`), and let them type the values.

## Phase 0: Start

1. Check that the app runs: `bin/setup` was done, `bundle exec rspec` passes. If it fails, fix that first or tell the user.
2. Ask what the advent is for (a team, a community, friends, a client) and for whom. This drives the texts and the design.
3. Ask which phases the user wants now. Default: all, in order.

## Phase 1: Global settings

Ask:

- **The app name** (`app_name` in `config/app.yml`): the header, page titles, emails, the admin panel.
- **The days:** 24 (December 1–24) or 31 (`advent_days`), and the year (`advent_year`; empty means the current year).
- **The time zone** (`time_zone`): a tz name, for example `Europe/Berlin`. Questions open at midnight in it.
- **The UI languages** (`config.i18n.available_locales` in `config/application.rb`) and the default one.
- **The content languages** (`content_locales` in `config/app.yml`): the languages for translations. Recommend the UI languages plus the languages people will likely write in.
- **Registration** (`oauth_registration`): `open`, `domains` (with `oauth_registration_domains`), or `closed` (invitations only).
- **The production host** (`host` in the `production:` section) and the email sender (`mailer.from`).

Do:

1. Edit `config/app.yml` (the `default` and `production` sections) and `config/application.rb`. Do not change the `test` section: the specs assume its values.
2. **A new UI language:** create `config/locales/<locale>.yml` with every key of `en.yml`. Translate it yourself (or with subagents for several languages). Check the key parity:

   ```sh
   ruby -ryaml -e 'def f(h,p=[])=h.flat_map{|k,v| v.is_a?(Hash) ? f(v,p+[k]) : [(p+[k]).join(".")]}; en=f(YAML.load_file("config/locales/en.yml")["en"]); Dir["config/locales/*.yml"].each{|x| l=File.basename(x,".yml"); o=f(YAML.load_file(x)[l]); puts "#{l}: missing #{(en-o).size}, extra #{(o-en).size}"}'
   ```

   Also add an about page for it (phase 2), or the page falls back to `about/index.html.erb`.
3. **A removed UI language:** remove its locale file and its `about/index.<locale>.html.erb`.

Check: `bin/rails runner 'p AppConfig.advent_dates, AppConfig.content_locales, I18n.available_locales'` (the config validates itself on load), then `bundle exec rspec`.

## Phase 2: Texts

Ask for the tone (formal, friendly, playful) and the main message: why this advent exists.

Do:

1. **The about page:** `app/views/about/index.<locale>.html.erb` for each UI language, and `index.html.erb` (the fallback, in English). Keep the structure: a description, "How it works" (short rules), a FAQ. Keep the dynamic values: the days (`AppConfig.advent_days`), the next year (`AppConfig.advent_year + 1`), the time zone offset. Show the drafts to the user before you write them.
2. **The sign-in intro:** `auth.sessions.new.about_text` and `about_link` in each locale file.
3. **Emails:** read `app/views/mailers/email.css.spec.md`, then adjust the templates in `app/views/mailers/` if the user wants a different tone.

Check: `bundle exec rspec spec/requests/about_spec.rb`, `bin/rails lookbook:spec` (the about page has a preview).

## Phase 3: Design

Ask:

- **The inspiration:** a website ("make it in the style of anycable.io"), a brand book, brand colors, fonts, a logo file.
- **The logo:** an SVG file from the user, an icon from the Tabler set, or the current rocket.
- **The decorations** (the animated page background, `layouts/_decorations`): keep, change the motif, or remove.

Do:

1. **Study the source.** For a website, fetch it (WebFetch, or a browser tool if one is available) and extract the colors, the fonts, the shapes (corner radii, shadows), and the mood. Show a short summary to the user and confirm it.
2. **Colors:** convert the brand colors to OKLCH ([oklch.com](https://oklch.com)) and set the knobs in `app/assets/stylesheets/theme.css`, and only there:
   - the hues and chromas (`--theme-primary-*`, `--theme-festive-*`, the neutral and dark tints, gold and silver); `tokens.css` derives all the tints from them;
   - the brand for each mode (`--theme-brand-light`, `--theme-brand-dark`): a saturated color usually needs a lighter version on a dark page (`var(--color-primary-bright)`);
   - the text on the brand (`--theme-on-brand-light`, `--theme-on-brand-dark`);
   - the page backgrounds (`--theme-page-light`, `--theme-page-dark`).
3. **Fonts:** `--theme-font-sans` and `--theme-font-mono` in `theme.css`. To self-host a web font, put the file into `app/assets/fonts/` and follow the commented `@font-face` example in `theme.css`. A wide font makes the UI look bigger: scale it down with `size-adjust` (for example, 90%).
4. **Shapes:** `--theme-radius` in `theme.css` (square corners: `0rem`, with a unit); shadows are tokens in `tokens.css`. The density is `--theme-space`; text sizes and spaces of each role (page titles, card paddings) are in `tokens.css`, listed in `docs/design-system.md`: change a role there, not the templates.
5. **Logo:** `app/views/shared/_logo.html.erb` (keep the markup, styles, and logic in that one file). Make `public/icon.svg` from the logo mark.
6. **Decorations:** change or empty `app/views/layouts/_decorations.html.erb`. It is a customizable component: do not couple other templates to it.
7. **The copies of the theme.** Emails, the admin panel, and the PNG icon cannot read the tokens. Update them after the theme is approved:
   - **`app/views/mailers/email.css`:** follow `app/views/mailers/email.css.spec.md`. Do not convert OKLCH to hex in your head: compute the light-mode values in a browser (a browser tool on any app page: `getComputedStyle` of an element with the token, drawn on a canvas for the hex value). `bin/bun herb-lint app/views/layouts/mailer.html.erb` (the `email-css-stylesheet` rule) reports a value that does not match the tokens.
   - **The Avo accent colors** (`config/initializers/avo.rb`): `color` is `--color-brand`, `content` is `--color-brand-hover`, `foreground` is `--color-on-brand`, in the light mode, as plain values. Compute them the same way.
   - **`public/icon.png`:** render it from `icon.svg` (512×512): `bundle exec ruby -rvips -e 'Vips::Image.thumbnail("public/icon.svg", 512).write_to_file("public/icon.png")'`.

Rules: component CSS has no literal values (use tokens); colors are OKLCH; every template keeps its styles scoped. `bin/bun herb-lint` enforces this.

Check: `bin/rails lookbook:spec`, `bin/bun herb-lint`, and the contrast: `bin/rails lookbook:spec:axe` (APCA, light and dark mode). The Git hooks do not run the contrast check, so run it after each change of the colors. For each failure, it gives the colors, the font, and the contrast (Lc) with the minimum. Fix the contrast in `theme.css` (or in the color tokens of `tokens.css`), not in component CSS. Then show the result: start the server (`bin/dev`), open the Lookbook previews (`/dev/lookbook`; the "theme" option switches light and dark, "viewport" shows a phone) and the main pages (the calendar, a question page, the profile, the sign-in page). Take screenshots if a browser tool is available, in both themes and at phone width: open a preview directly with `?_display=%7B%22theme%22%3A%22dark%22%7D` (`{"theme":"dark"}`, URL-escaped; add `"viewport":"mobile"`). Iterate with the user until they approve.

## Phase 4: LLM

Ask:

- **Translations:** on or off, and the provider: Anthropic (default, `claude-haiku-5-5`), OpenAI, Gemini, or another [RubyLLM](https://rubyllm.com) provider.
- **Cover images:** on or off, and the provider (default: Gemini `gemini-3.1-flash-image`).
- **Style references:** images for the covers in the brand style (a mascot, an illustration style).

Do:

1. The models: `translation_model` and `cover_model` in `LLMConfig` (`config/configs/llm_config.rb`), or `llm.translation_model` and `llm.cover_model` in the credentials.
2. **A new provider:** add its API key attribute to `LLMConfig` (`openai_api_key`) and pass it in `config/initializers/ruby_llm.rb`. Add a fake value to `config/llm.yml` (`test:`).
3. Tell the user to set the keys: `llm.<provider>_api_key` in the credentials (or `LLM_<PROVIDER>_API_KEY`).
4. **References:** copy the user's images into `app/agents/question/cover_generator_agent/refs/` (1–3 images). The agent reads only PNG, JPEG, and WebP: convert other formats (AVIF, HEIC) to WebP with libvips (`bundle exec ruby -rvips -e 'Vips::Image.new_from_file(ARGV[0]).write_to_file(ARGV[1])' image.avif image.webp`), and tell the user. Remove `redprint.png` if it does not fit the new style.
5. Tune the prompts if needed: `app/agents/translator_agent/instructions.txt.erb`, `app/agents/question/cover_generator_agent/prompt.txt.erb`.

Check (with real keys): `bin/rails "checks:llm:translate[Hello,es]"`, `bin/rails "checks:llm:cover[Hello]"`. Then generate one cover from the admin panel ("Generate cover" on a question) and show it to the user.

## Phase 5: Sign-in

Ask which providers: GitHub, Google, or none (magic links and invitations only).

Do: give the user the steps from `docs/production.md` (section 7) with their host in the callback URLs. Tell them which keys to set (`github.client_id`, `github.client_secret`, `google.client_id`, `google.client_secret`). A provider without keys hides its button.

For development, the callback host is `http://localhost:3000`; a separate OAuth app for development is easier.

## Phase 6: Deployment

Ask:

- **Where:** a VPS with Kamal (the default config), a platform with a `Procfile` (Laravel Cloud, Heroku and similar), another Docker platform (Fly.io, Render), or "not now".
- **The domain**, and who handles DNS and HTTPS (the app expects a proxy that terminates SSL).
- **The database:** SQLite on a persistent volume (default), or PostgreSQL (needed when the platform has no persistent disk).
- **Uploads:** on the volume (default) or in an S3-compatible bucket (needed without a persistent disk, or with more than one server).
- **Backups:** Litestream to S3-compatible storage, volume snapshots, the provider's point-in-time restore (PostgreSQL), or none (warn about the risk).
- **Email:** the SMTP provider, and a verified sender domain.
- **AnyCable:** the server inside the container (default, one app server), or managed [AnyCable+](https://plus.anycable.io) (AnyCable Pro for free; needed for several app servers).
- **Images:** imgproxy now or later (the setup is ready; recommend later for small advents).

Do, by the answers:

1. **Production credentials:** `bin/rails credentials:edit --environment production` (the user runs it and types the secrets). Commit `config/credentials/production.yml.enc`; the key stays out of git.
2. **Kamal:** `config/deploy.yml`: `service`, `image`, `servers`, `registry`, the `proxy` host, the volume, and the AnyCable env (`ANYCABLE_WEBSOCKET_URL`, `ANYCABLE_ALLOWED_ORIGINS` with the host). Check `.kamal/secrets`.
3. **A platform with a `Procfile`:** follow "Platforms with a Procfile" in `docs/production.md`: the `web` command, the deploy command, the `bin/jobs` worker, one instance, the env variables. The `Dockerfile`, `config/deploy.yml`, and `.kamal/` are not used: the user can delete them.
4. **Another Docker platform:** write its config from the Dockerfile and `config/deploy.yml` (the same env variables, a persistent volume at `/rails/storage`, one instance). `config/deploy.yml` and `.kamal/` are not used.
5. **PostgreSQL:** replace the `sqlite3` gem with `pg`, point `config/database.yml` to `DATABASE_URL`, and run `bin/rails solid_queue:install` (the schema of the job queue for PostgreSQL). No other code changes.
6. **A bucket:** the user sets `AWS_BUCKET`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_ENDPOINT_URL` (not for AWS), or `aws.*` in the credentials. The app switches to the `s3` service by itself (`S3Config`).
7. **Litestream:** add the setup that the user chose (the gem `litestream` with its config, or a sidecar), with the bucket keys in the credentials.
8. **SMTP:** the `smtp.*` and `mailer.*` keys.
9. **imgproxy:** follow "Optional: imgproxy for images" in `docs/production.md`.
10. **AnyCable+:** read https://docs.anycable.io/plus/agent-ready.md and follow it, together with "Or: managed AnyCable" in `docs/production.md` (section 5). Use the `anycable-plus` CLI: the user approves `anycable-plus login` in the browser; then `anycable-plus cable create <app-name> --framework rails --wait` (on the free plan, ask which cable to reuse if the quota is full). `anycable-plus cable info <ID> --env` prints `ANYCABLE_WEBSOCKET_URL`, `ANYCABLE_HTTP_BROADCAST_URL`, and `ANYCABLE_SECRET`: put the URLs into the deploy config, and the secret only into the deploy secrets or the credentials (never into a tracked file, never into the log). The env variables override the in-container settings (`config/anycable.yml` sends broadcasts to `localhost:8080` by default).

Go through every item of `docs/production.md` with the user and mark each one done, skipped, or open in `SETUP.local.md`. Do not run the deploy yourself: give the user the commands (`kamal setup`, then `kamal deploy`, or the steps of their platform) and the after-deploy checks: `bin/rails checks:cable` (Rails reaches AnyCable), `bin/rails checks:s3` (with a bucket), `bin/rails "checks:imgproxy[200,100]"` (with imgproxy), a test email (`checks:send_email`), the LLM checks, and the first admin (section 10 of `docs/production.md`).

## Phase 7: Verify

Run everything and report:

1. `bundle exec rspec`, `bundle exec rspec spec/system`, `bin/rails lookbook:spec`.
2. `bin/rubocop`, `bin/bun herb-lint`, `bundle exec archspec check`, Brakeman (`bin/brakeman`).
3. The config loads in production: `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails runner 'p AppConfig.host, AppConfig.advent_dates'`.
4. Each UI locale has an about page: `app/views/about/index.<locale>.html.erb` for every locale in `config.i18n.available_locales` (English can use `index.html.erb`).
5. Leftovers of the redprint: search for "My Advent", "example.com", "redprints_advent" and the sample texts (outside the `test` section of `config/app.yml`), and list what the user still needs to change.
6. Ask the user to click through the app in a browser: sign in, open a question, answer, comment, react, translate, the notifications, the admin panel.

Finish with a summary: what is done, what is skipped, what the user must do (secrets, DNS, OAuth apps, the first deploy), and the open questions. Keep the same summary in `SETUP.local.md`.
