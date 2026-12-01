# Production checklist

The app runs as one Docker container: Puma serves the app, [Thruster](https://github.com/anycable/thruster) serves the assets and runs the AnyCable server, and Solid Queue runs the jobs inside Puma. The repository has a production `Dockerfile` and a [Kamal](https://kamal-deploy.org) configuration (`config/deploy.yml`). Any platform that runs a Docker container with a persistent disk works too.

Go through the list before the first deploy.

## 1. A server and a domain

- [ ] A server (or a platform) that runs Docker, with a persistent disk. One small server is enough for hundreds of users.
- [ ] A domain, and HTTPS. With Kamal, turn on the proxy in `config/deploy.yml` (`proxy: ssl: true, host: advent.example.com`), and `config.assume_ssl` and `config.force_ssl` in `config/environments/production.rb`.
- [ ] `host` in the `production:` section of `config/app.yml` (links in emails use it).
- [ ] `servers`, `registry`, and `image` in `config/deploy.yml`.

## 2. The database

The app uses SQLite: `storage/production.sqlite3` (the data) and `storage/production_queue.sqlite3` (the jobs).

- [ ] The `storage/` folder is on a persistent volume. The Kamal configuration mounts one: `redprints_advent_storage:/rails/storage`. Without it, a deploy deletes the data.
- [ ] Backups. We recommend [Litestream](https://litestream.io): it copies the database to S3-compatible storage all the time. Alternatively, copy the volume on a schedule.

## 3. Uploads

Avatars, covers, and the images in answers are Active Storage files.

- [ ] **On the volume** (the default): the `local` service writes the files to `storage/`, on the same persistent volume as the database. Include them in the backups.
- [ ] **Or in a bucket:** configure an S3-compatible service in `config/storage.yml` and set `config.active_storage.service` in `production.rb`. Use this when you run more than one server.

## 4. Secrets

Kamal reads the secrets from `.kamal/secrets`. The app needs two of them as env variables:

- [ ] `RAILS_MASTER_KEY`: the key of the production credentials. Put the other secrets (below) into the credentials, or into env variables.
- [ ] `ANYCABLE_SECRET`: a long random string (`openssl rand -hex 32`). AnyCable and Rails use it to sign tokens and stream names.

## 5. AnyCable

The production server reads its settings from env variables only (`anycable.toml` is for development, and the Docker image does not include it). `config/deploy.yml` sets them:

| Variable | Value |
|---|---|
| `ANYCABLE_SECRET` | The secret (see above) |
| `ANYCABLE_WEBSOCKET_URL` | `wss://<your host>/cable` |
| `ANYCABLE_ALLOWED_ORIGINS` | `<your host>` |
| `ANYCABLE_NORPC` | `true` |
| `ANYCABLE_ENFORCE_JWT` | `true` |
| `ANYCABLE_TURBO_STREAMS` | `true` |
| `ANYCABLE_PRESETS` | `broker`: reliable streams and presence |
| `ANYCABLE_STREAMS_WHISPER` | `true`: typing indicators |

- [ ] Check all the variables above in `config/deploy.yml`.
- [ ] One server: the broker keeps its data in memory, which is correct for one node. For several servers, AnyCable needs a shared broker (Redis, with AnyCable Pro) and a pub/sub adapter.

**Or: managed AnyCable.** [AnyCable+](https://plus.anycable.io) runs AnyCable Pro servers for you: your app connects to a hosted "cable" and sends broadcasts to it over HTTP. The app needs no WebSocket server in its container, and any number of app servers can use the same cable.

## 6. Email

The app sends magic links, invitations, notifications, and digests.

- [ ] An SMTP provider (Postmark, Resend, Amazon SES, Mailgun, or another one). Set `smtp.address`, `smtp.port`, `smtp.username`, `smtp.password` (credentials or `SMTP_*` env variables).
- [ ] The sender: `mailer.from` (and optionally `mailer.reply_to`). Use an address on a domain that you verified with the provider (SPF and DKIM records), or emails go to spam.
- [ ] Send a test email after the deploy: `kamal app exec 'bin/rails "checks:send_email[you@example.com]"'`.

## 7. Sign-in with OAuth (optional)

Without OAuth, people sign in with magic links and invitations. With it, they can sign in with GitHub or Google. Use `oauth_registration` in `config/app.yml` to choose who can create an account.

**GitHub:**

1. Open GitHub → Settings → Developer settings → OAuth Apps → New OAuth App (for an organization: the organization settings).
2. Homepage URL: `https://<your host>`. Authorization callback URL: `https://<your host>/auth/github/callback`.
3. Generate a client secret. Set `github.client_id` and `github.client_secret`.

**Google:**

1. Open the [Google Cloud console](https://console.cloud.google.com) and create a project (or select one).
2. APIs & Services → OAuth consent screen: set the app name and the support email. For people outside your Google Workspace, choose "External" and publish the app.
3. APIs & Services → Credentials → Create credentials → OAuth client ID → Web application. Authorized redirect URI: `https://<your host>/auth/google_oauth2/callback`.
4. Set `google.client_id` and `google.client_secret`.

## 8. LLM (optional)

- [ ] `llm.anthropic_api_key` for translations (the model: `llm.translation_model`).
- [ ] `llm.gemini_api_key` for cover images (the model: `llm.cover_model`).
- [ ] Check them after the deploy: `bin/rails "checks:llm:translate[Hello,es]"` and `bin/rails "checks:llm:cover[Hello]"`.

## 9. Jobs

Solid Queue runs inside Puma (`SOLID_QUEUE_IN_PUMA` in `config/deploy.yml`). The recurring tasks are in `config/recurring.yml`: open the questions of the day (at midnight in the app time zone), send the digests, and purge unused uploads. Admins can see the jobs at `/dev/jobs`.

## 10. The first admin

After the first deploy, create an admin in the console:

```sh
kamal console
```

```ruby
User.create!(name: "Your Name", email: "you@example.com", admin: true)
```

Then sign in with a magic link to this email (or with OAuth, if the account has the same email). Invite the other users from the admin panel (`/admin`).

## Optional: imgproxy for images

By default, Rails resizes the images (with libvips) on the first request of each size, and serves them through a redirect. For more users or large images, use [imgproxy](https://imgproxy.net) with [imgproxy-rails](https://github.com/imgproxy/imgproxy-rails):

- imgproxy resizes the images on the fly, outside the Rails process, and a CDN can cache the results.
- Rails only builds signed imgproxy URLs: no image processing in the app.

How to add it:

1. Run imgproxy next to the app (a Kamal accessory, or a hosted service). It must be able to read the uploads: a bucket is the simple option (section 3).
2. Add the `imgproxy-rails` gem and set `config.active_storage.resolve_model_to_route = :imgproxy_active_storage` in `production.rb`.
3. Set the imgproxy endpoint and the signing key and salt (see the imgproxy-rails README).
