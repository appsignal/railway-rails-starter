# Railway Rails Starter

A Rails 8 starter app for [Railway](https://railway.com), with
[AppSignal](https://www.appsignal.com) error and performance monitoring set up.

## What the template deploys

- A Rails 8.1 app on Ruby 4.0, built from the `Dockerfile` in this repo.
- A Railway Postgres database.

The app uses one database for everything. Solid Cache, Solid Queue, and Solid
Cable keep their tables in the main Postgres database, so you don't need extra
databases or Redis. Background jobs run inside the web process
(`SOLID_QUEUE_IN_PUMA`), so one service handles both.

On every deploy, the app runs `bin/rails db:prepare` before it starts. On the
first deploy, that creates all tables. After that, it runs new migrations.

## Variables

| Variable | Required | What it does |
| --- | --- | --- |
| `APPSIGNAL_PUSH_API_KEY` | To enable monitoring | Your AppSignal Push API key. Without it, the app runs normally, but AppSignal stays off. |
| `SECRET_KEY_BASE` | Yes | Signs and encrypts cookies and sessions. The template generates it. |
| `DATABASE_URL` | Yes | The Postgres connection string. The template sets it from the Postgres service. |
| `APPSIGNAL_APP_NAME` | No | The app name in AppSignal. Defaults to `Railway Rails Starter`. |

The app doesn't use Rails encrypted credentials, so you don't need
`RAILS_MASTER_KEY`.

### Get your Push API key

1. Sign in to [AppSignal](https://appsignal.com), or create an account.
2. Open your app's settings and go to **Push & deploy**.
3. Copy the Push API key.
4. In Railway, add it to the Rails service as `APPSIGNAL_PUSH_API_KEY` and
   redeploy.

AppSignal reports only from production, and only when the key is set.

## Check that it works

1. Open your app's Railway URL. The home page confirms the app is running and
   shows whether AppSignal is active.
2. On the home page, select **Raise a test error**, or visit `/error`. This
   raises a test exception on purpose, so you see an error page.
3. Open your app in AppSignal. The `PagesController::TestError` error shows up
   under error incidents within a minute or two.

`/up` is the health check. It returns `200` when the app has booted.

## Local development

You need Ruby 4.0.10 (see `.ruby-version`) and a running Postgres.

```sh
bin/setup
```

`bin/setup` installs gems, prepares the development database, and starts the
server. To start the server again later:

```sh
bin/rails server
```

Then open <http://localhost:3000>. AppSignal stays off in development.

## Publish as a Railway template

Railway templates hold the service settings and variables, so you set these
in the template editor rather than in this repo.

**Postgres service:** add a Railway Postgres database named `Postgres`.

**Rails service:** deploy from this repo, with these variables:

```
DATABASE_URL=${{Postgres.DATABASE_URL}}
SECRET_KEY_BASE=${{secret(128, "abcdef0123456789")}}
APPSIGNAL_PUSH_API_KEY=
```

Leave `APPSIGNAL_PUSH_API_KEY` empty, so each person deploying the template
pastes their own key.

In the Rails service settings:

- Set the healthcheck path to `/up`.
- Turn on public networking (HTTP), so the service gets a Railway domain.

Railway builds the `Dockerfile` automatically, so the repo needs no Railway
config file.

## How it's set up

This is a standard `rails new` app (PostgreSQL, no Kamal, no tests) with
these changes:

- **One database:** production connects with `DATABASE_URL` only. The Solid
  Cache, Solid Queue, and Solid Cable schemas are regular migrations in
  `db/migrate`, rather than separate databases.
- **Ports:** Railway sets `PORT`. `bin/docker-entrypoint` sets Thruster's
  `HTTP_PORT` to it, and Thruster runs Puma behind it on port 3000.
- **Secrets:** no `config/credentials.yml.enc` or `master.key`.
  `SECRET_KEY_BASE` comes from the environment.
- **AppSignal:** the `appsignal` gem, configured in `config/appsignal.rb` from
  environment variables. The file holds no keys.
- **Pages:** a home page (`/`) and a test error route (`/error`).

## License

MIT. See [LICENSE](LICENSE).
