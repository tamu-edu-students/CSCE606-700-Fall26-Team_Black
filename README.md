# R@1D

R@1D is a Rails 8 bug-tracking application for development teams. It supports
account registration and password recovery, projects, project memberships,
role-specific project actions, bugs, bug comments, and a team dashboard.

See the [project proposal](project_proposal.md) for the original requirements.

## Technology stack

- Ruby 3.4.10 and Rails 8.1.4
- SQLite in development and test
- PostgreSQL in production
- Devise authentication
- Puma, Propshaft, Hotwire/Turbo, and Stimulus
- Action Mailer with SendGrid SMTP configured in production
- RSpec, Cucumber, Capybara, and Selenium for tests

## Local setup

### Prerequisites

- Git
- Ruby 3.4.10
- Bundler
- PostgreSQL only for production; development and test use SQLite

### Clone and install

```sh
git clone https://github.com/tamu-edu-students/CSCE606-700-Fall26-Team_Black.git
cd CSCE606-700-Fall26-Team_Black

bin/setup
```

`bin/setup` installs gems, prepares the SQLite databases, and starts the
development server. To prepare dependencies without starting the server:

```sh
bin/setup --skip-server
```

Start or restart the development server separately with:

```sh
bin/dev
```

The application is available at <http://localhost:3000>. The main routes are:

- `/users/sign_up` - create an account
- `/users/sign_in` - sign in
- `/users/password/new` - request a password reset
- `/projects` - project list
- `/up` - Rails health check

Development password-reset emails use the local default mail configuration.
The reset link is built for `localhost:3000`.

### Demo data

Load demo users, projects, memberships, bugs, and comments with:

```sh
bin/rails db:seed
```

Demo accounts use `password123`:

| Username | Email | Project role |
| --- | --- | --- |
| bossman | bossman@raid.com | manager |
| teamleader | leader@raid.com | admin |
| bootdev | bootdev@raid.com | developer |

Demo credentials are for local demonstration only.

## Configuration

| Variable | Environment | Purpose |
| --- | --- | --- |
| `SENDGRID_API_KEY` | Production | SendGrid API key used as the SMTP password |
| `DATABASE_URL` | Production | PostgreSQL connection string |
| `RAILS_MASTER_KEY` | Production | Key for encrypted Rails credentials, if credentials are used |
| `SECRET_KEY_BASE` | Production | Rails session and secret key |
| `RAILS_MAX_THREADS` | Optional | Database and Puma thread count |

`APP_HOST` and `MAILER_FROM` are not read by the current application. The
production mail host and sender are configured directly in Rails source:

- Password-reset links use `ra1d-c0f2cca20852.herokuapp.com`
- Devise mail is sent from `yield_hearses.2g@icloud.com`
- `ApplicationMailer` has a separate placeholder default of `from@example.com`

## Testing

Run the unit/request suite:

```sh
bundle exec rspec
```

Run the Cucumber acceptance suite:

```sh
bundle exec cucumber
```

Run the repository's combined CI task:

```sh
bin/ci
```

Useful standalone checks:

```sh
bundle exec rubocop
bundle exec brakeman
bundle exec bundler-audit
```

## Deploy to Heroku

The repository contains a `Procfile` and PostgreSQL production configuration
in `config/database.yml`.

### 1. Create the app and database

Install and authenticate the Heroku CLI, then run from the repository root:

```sh
heroku login
heroku create YOUR_APP_NAME
heroku addons:create heroku-postgresql:essential-0
```

Replace `YOUR_APP_NAME` with a unique Heroku app name. Heroku sets
`DATABASE_URL` automatically when the PostgreSQL add-on is attached.

### 2. Set Rails production secrets

```sh
heroku config:set RAILS_ENV=production
heroku config:set SECRET_KEY_BASE="$(bin/rails secret)"
```

Keep `SECRET_KEY_BASE`, `SENDGRID_API_KEY`, and any Rails credential keys out
of Git.

If the deployment uses `config/credentials.yml.enc`, also set the matching
Rails master key:

```sh
heroku config:set RAILS_MASTER_KEY="the-key-used-to-encrypt-config/credentials.yml.enc"
```

The repository does not currently include `config/master.key`, so
`SECRET_KEY_BASE` is sufficient unless credentials are otherwise provisioned.

### 3. Confirm the public hostname

The current production code has a fixed host of
`ra1d-c0f2cca20852.herokuapp.com` in
`config/environments/production.rb`. A clone deployed under another Heroku app
name or custom domain will therefore build password-reset links for the old
host until that production setting is updated in source and redeployed.
Environment variables do not replace this host automatically.

### 4. Configure SendGrid

Create a SendGrid account and an API key with permission to send mail. In the
SendGrid dashboard, verify the address that will appear as the From address
(Sender Authentication or Single Sender Verification).

For the sender currently used by Devise, verify
`yield_hearses.2g@icloud.com` in SendGrid or configure Sender Authentication
for the corresponding domain. Then set the API key on Heroku:

```sh
heroku config:set SENDGRID_API_KEY="SG.your-real-api-key"
```

The production configuration sends SMTP through `smtp.sendgrid.net:587` with
username `apikey` and `SENDGRID_API_KEY` as the password. Use the key directly;
do not commit it to `.env`, Rails credentials, or source code.

### 5. Deploy and migrate

```sh
git push heroku main
heroku run --app YOUR_APP_NAME bin/rails db:migrate
heroku ps:restart --app YOUR_APP_NAME
```

If the Heroku Git remote has not been added:

```sh
heroku git:remote --app YOUR_APP_NAME
```

After deployment:

```sh
heroku open --app YOUR_APP_NAME
curl "https://YOUR_APP_NAME.herokuapp.com/up"
heroku logs --tail --app YOUR_APP_NAME
```

### 6. Optional production seed

Seeding production is optional and is intended only when demo data is wanted:

```sh
heroku run --app YOUR_APP_NAME bin/rails db:seed
```

To verify password recovery, register or use a real test account, open
**Forgot your password?**, submit the address, and inspect delivery in SendGrid
and in the Heroku logs. The reset email uses the fixed production host and the
Devise sender configured in source.

## Deployment notes

- Heroku PostgreSQL is configured through `DATABASE_URL`; no separate
  `config/database.yml` production credentials are required.
- Run migrations after every deployment containing a schema change.
- Production logs are written to stdout.
- The root page supports signed-in and signed-out Devise flows.
- `SENDGRID_API_KEY` can be rotated in Heroku Config Vars without a code change.
- Password-reset links use the fixed host in
  `config/environments/production.rb`, not an `APP_HOST` environment variable.

## Application model

- `User` provides Devise authentication.
- `Project` has an owner and has many bugs and memberships.
- `Membership` stores `developer`, `manager`, or `admin` on a per-project basis.
- `Bug` belongs to a project and submitter and has comments.
- `Comment` belongs to a bug and user.
- Authorization methods enforce some project and bug actions, so retain those
  checks when extending controllers or views.
