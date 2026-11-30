# sloop-auth

Authentication controllers and views for Rails applications.

## Installation

Add the gem to the host application's `Gemfile`:

```ruby
gem "sloop-auth", github: "stable-loop/sloop-auth", require: "sloop/auth"
```

Install the dependencies:

```bash
bundle install
```

The gem loads Devise, Pundit, Haml, Google OAuth2, and OmniAuth Rails CSRF protection. Its Devise initializer is loaded by the engine, including the host application's `Cred` Google OAuth credentials.

## Initialization

From the root of the host Rails application, run:

```bash
bundle exec sloop-auth init
```

This copies the authentication files required by the host application:

- `db/migrate/20261127172027_devise_create_users.rb`
- `db/migrate/20261127172028_add_fields_to_user.rb`
- `db/migrate/20261127172029_add_name_to_users.rb`
- `app/policies/application_policy.rb`
- `app/models/user.rb`
- `spec/models/user_spec.rb`
- `spec/factories/users.rb`

The files are stored as templates in the gem and copied into the corresponding
paths in the current host application. Existing files with the same names are
replaced. After copying them, the command runs:

```bash
bin/rails db:migrate
```

After a successful migration, it reminds you to configure the project's
`google_oauth_client_id`, `google_oauth_client_secret`, and
`google_oauth_refresh_token` in the host application's credentials. Create the
OAuth client in Google Cloud Console and obtain the refresh token through OAuth
authorization.

It also adds the Devise and Google sign-in routes directly to
`config/routes.rb` if they are not already present:

```ruby
devise_for :users, controllers: {
  omniauth_callbacks: "users/omniauth_callbacks",
  sessions: "users/sessions",
  registrations: "users/registrations"
}
post "users/google_sign_in", to: "users/google_sign_ins#create"
```

Documentation pages, layouts, PWA, localization and pricing are provided by
`sloop-base`. Install it and run `bundle exec sloop-base skeleton` in the host
application if those features are needed.

## Included controllers

- `Users::GoogleSignInsController`
- `Users::OmniauthCallbacksController`
- `Users::RegistrationsController`
- `Users::SessionsController`

The gem also provides the `User::SloopAuth` concern, which configures Devise,
Google OAuth, password complexity validation, and `User.from_google`.

## Included views

- Devise views under `app/views/devise`
- Data partials used by the navbar

The engine gives Devise controllers priority for the Devise views supplied by the gem without changing view lookup priority for the host application's other controllers.
