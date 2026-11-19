# Docker for Development

Source: [Ruby on Whales: Dockerizing Ruby and Rails development](https://evilmartians.com/chronicles/ruby-on-whales-docker-for-ruby-rails-development).

## Installation

- Docker installed.

For MacOS just use the [official app](https://docs.docker.com/engine/installation/mac/).

- [`dip`](https://github.com/bibendi/dip) installed.

You can install `dip` as Ruby gem:

```sh
gem install dip
```

## Provisioning

When using Dip it could be done with a single command:

```sh
dip provision
```

## Running

```sh
dip rails s
```

## Developing with Dip
### Using Claude

You run Claude within Docker as follows:

```sh
dip claude
```

You will need to authenticate it on the first launch.

Note that it runs with `--dangerously-skip-permissions` by default. The sessions, plugins, skills, etc persist between runs (stored in a volume).

To update the Claude CLI, run:

```sh
dip claude:update
```

The CLI binaries live in the `claude_cli` volume, so the update persists between runs without rebuilding the image. Note that rebuilding the image doesn't update the CLI once the volume exists; use `dip claude:update` instead (or remove the volume).

### Guidance for agents

An agent that you start with `dip claude` runs inside the `rails` container. The container has the `DOCKER=true` environment variable.

In the container:

- Do not use `dip`. It is not installed in the container. Run the commands from `AGENTS.md` directly (for example, `bundle exec rspec`, not `dip rspec`).
- The app's dependencies (gems, Bun, Chromium for system tests) and the SQLite databases are available. The volumes keep them between runs, so the changes are shared with your `dip` commands on the host.
- `bin/rails s` starts a server that is available only inside the container (`curl http://localhost:3000`). The host gets port 3000 from `dip rails s` only.
- Lefthook: `compose.yml` replaces the host's `lefthook-local.yml` (with the `dip` templates) with a file without them, so the hooks run the commands directly.

### Useful commands

```sh
# run rails console
dip rails c

# run rails server with debugging capabilities (i.e., `debugger` would work)
dip rails s

# or run the while web app (with all the dependencies)
dip up web

# run migrations
dip rails db:migrate

# pass env variables into application
dip VERSION=20100905201547 rails db:migrate:down

# simply launch bash within app directory (with dependencies up)
dip runner

# execute an arbitrary command via Bash
dip bash -c 'ls -al tmp/cache'

# Additional commands

# update gems or packages
dip bundle install

# run tests
dip rspec

# shutdown all containers
dip down
```

## Lefthook

Copy the `.dockerdev/lefthook-local.example.yml` to the project's root as `lefthook-local.yml` to run Lefthook commands via Docker.
