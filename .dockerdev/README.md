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

### Coding agents

After `dip provision`, run `dip install:agents` to install or update both CLIs. You can also install and update them individually.

| Agent | Install or update | Run |
| --- | --- | --- |
| Claude Code | `dip install:claude` | `dip claude` |
| OpenAI Codex | `dip install:codex` | `dip codex` |

Sign in on first use. For Codex, enable device code login in your ChatGPT settings, then run `dip codex login --device-auth` and open the link in your browser. See [Codex authentication](https://learn.chatgpt.com/docs/auth#login-on-headless-devices).

If Codex reports that `bwrap` cannot create a namespace, run `dip codex --sandbox danger-full-access` to use Docker for isolation. See [Codex sandboxing in Docker](https://learn.chatgpt.com/docs/agent-approvals-security#run-codex-in-dev-containers).

`dip claude` skips Claude's permission prompts. You can also update Claude Code with `dip claude:update`.

Docker volumes keep both CLIs and their state across container runs and image rebuilds. If you used the previous Docker setup, run `dip install:claude` to install Claude Code into the new `agent_cli` volume. Your Claude state and sign-in are stored separately.

### Guidance for agents

An agent that you start with `dip claude` or `dip codex` runs inside the `rails` container. The container has the `DOCKER=true` environment variable.

In the container:

- Do not use `dip`. It is not installed in the container. Run the commands from `AGENTS.md` directly (for example, `bundle exec rspec`, not `dip rspec`).
- The app's dependencies (gems, Bun, Chromium for system tests) and the SQLite databases are available. The volumes keep them between runs, so the changes are shared with your `dip` commands on the host.
- `bin/rails s` starts a server that is available only inside the container (`curl http://localhost:3000`). The host gets port 3000 from `dip rails s` only.
- Lefthook: `compose.yml` replaces the host's `lefthook-local.yml` (with the `dip` templates) with a file without them, so the hooks run the commands directly.

### Language servers in Zed

Two scripts start the language servers in the `rails` container:

- `.dockerdev/ruby-lsp`: Ruby LSP (`dip ruby-lsp`).
- `.dockerdev/herb-lsp`: Herb Language Server for HTML+ERB templates (`dip herb-lsp`). It runs `@herb-tools/language-server` from `package.json` with Bun, because the container has no Node.js.

The container mounts the project at the same path as on the host, so the file paths are the same for the editor and the server.

To use it in Zed, add this to `.zed/settings.json` (the folder is git-ignored):

```json
{
  "languages": {
    "Ruby": {
      "language_servers": ["ruby-lsp", "!solargraph", "!rubocop", "!sorbet", "!kanayago", "!steep", "!fuzzy-ruby-server", "..."]
    }
  },
  "lsp": {
    "herb": {
      "binary": {
        "path": ".dockerdev/herb-lsp",
        "arguments": ["--stdio"]
      }
    },
    "ruby-lsp": {
      "binary": {
        "path": ".dockerdev/ruby-lsp"
      },
      "initialization_options": {
        "formatter": "rubocop",
        "linters": ["rubocop"],
        "enabledFeatures": {
          "diagnostics": true
        }
      }
    }
  }
}
```

Notes:

- Put `binary` directly in `lsp.<server>`, not in `lsp.<server>.settings`. Zed sends `settings` to the server and ignores `binary` there, so it starts the local server.
- The Ruby extension of Zed has the `herb` server and enables it for HTML+ERB files by default.
- The Herb Language Server requires the `--stdio` argument. Ruby LSP uses stdio by default.
- Zed sends its process ID to the Herb Language Server, and the server stops when this process does not exist. The container does not see the processes of the host, so the server stops with code 1 a few seconds after the start. The `herb-lsp` command of `dip.yml` sets `--clientProcessId=1` (the main process of the container) to prevent this.
- Zed must find `dip` in the `PATH` of your login shell.
- To check it, run `dev: open language server logs` in Zed. The log shows the command that started the server.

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
