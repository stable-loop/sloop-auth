# sloop-auth

Authentication controllers and views for Rails applications.

## Table of contents

- [Installation](#installation)
- [Enabling user impersonation](#enabling-user-impersonation)
- [Initialization](#initialization)
- [Included controllers](#included-controllers)
- [Included views](#included-views)
- [License](#license)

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

## Enabling user impersonation

> [!WARNING]
> **Configure `sloop-data` in the host application before enabling impersonation with `sloop-auth`.** The impersonation controls rely on `sloop-data`'s data users resource and provided partials. Complete the `sloop-data` setup first.

`sloop-data` declares `pretender` as a runtime dependency and loads it, so do not add a separate `pretender` entry to the application's `Gemfile`.

Add Pretender's setup to the host application's controller (merge this line into an existing controller rather than replacing it):

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  impersonates :user
end
```

Add routes for starting and stopping impersonation:

```ruby
# config/routes.rb
resources :users, only: [:index] do
  get :impersonate, on: :member
  get :stop_impersonating, on: :collection
end
```

Implement the actions in the host application's `UsersController`. Authenticate the caller and authorize impersonation before switching users:

```ruby
# app/controllers/users_controller.rb
class UsersController < ApplicationController
  before_action :authenticate_user!

  def impersonate
    target_user = User.find(params[:id])
    authorize target_user
    impersonate_user(target_user)
    redirect_to root_path
  end

  def stop_impersonating
    stop_impersonating_user
    redirect_to root_path
  end
end
```

Make the action admin-only in the Pundit policy. `authorize target_user` uses the `impersonate?` query:

```ruby
# app/policies/user_policy.rb
class UserPolicy < ApplicationPolicy
  def impersonate? = user.admin?
end
```

The `sloop-data` gem provides `data/users/_extra_buttons.html.haml`, which adds an impersonation link to the standard user record buttons. To show the stop-impersonating button in the navigation, render the provided partial inside a navigation list:

```haml
%ul.navbar-nav
  - if user_signed_in?
    = render "data/stop_impersonating"
```

Pretender also provides `true_user` for the authenticated user while `current_user` refers to the impersonated user. The host app remains responsible for its authentication, routes, controller actions, and authorization policy.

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

## License

Under [MIT License](https://opensource.org/license/MIT)

Copyright (c) 2026 [Stableloop](https://stableloop.dev).
