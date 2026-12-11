# Radiant Scheduler

Publish and expiry dates for Rails 8 apps. Content editors set when a page
appears on the live site and when it disappears; outside that window it
returns a 404 to visitors, while editors can still see and edit it.

This is a Rails engine for **Ruby 3.3+** and **Rails 8.0 / 8.1**, descended
from the [Radiant CMS Scheduler extension](https://github.com/radiant/radiant-scheduler-extension)
by Sean Cribbs. It no longer needs Radiant; it works with any Active Record
model, such as a `Page`.

## Install

Add the gem to your app's Gemfile:

```ruby
gem "radiant_scheduler", github: "dsatch/radiant-scheduler-extension", branch: "master"
```

Then add the date columns (to `pages` by default, or name another table) and
migrate:

```sh
bundle install
bin/rails generate radiant_scheduler:install        # or: ... install articles
bin/rails db:migrate
```

This adds two nullable `date` columns, `appears_on` and `expires_on`.

## Use

### Model

```ruby
class Page < ApplicationRecord
  include RadiantScheduler::Schedulable
end
```

A page is **published** on a day when it has appeared (blank, or on/before
that day) and has not expired (blank, or after that day). It shows on its
publish date and is hidden from its expiration date onwards. Dates use the
app's time zone (`Date.current`).

```ruby
Page.published                     # published today
Page.published(Date.new(2027, 1, 1))
page.published?                    # same rule for one record
page.scheduled?                    # either date set?

Page.with_published_only do        # every Page query in the block, including
  Page.find_by(slug: "news")       # associations like page.children, only
end                                # sees published pages
```

Saving checks that the expiration date is after the publish date.

### Public controller

```ruby
class PagesController < ApplicationController
  include RadiantScheduler::ControllerScheduling
  only_show_published Page          # accepts several models and around_action options

  def show
    @page = Page.find_by!(slug: params[:slug])   # 404 when scheduled out
  end

  private

  # Let editors preview scheduled pages (Radiant did this on its "dev" host).
  def show_unpublished_content?
    request.host.start_with?("dev.")
  end
end
```

Leave admin/editing controllers without `only_show_published` so editors can
reach every page.

### Edit form

```erb
<%= form_with model: @page do |form| %>
  <%= render "radiant_scheduler/fields", form: form %>
<% end %>
```

This renders a "Scheduler" fieldset with **Publish date** and **Expiration
date** date fields. Permit `:appears_on` and `:expires_on` in your controller.

## Upgrading from the Radiant extension

| Radiant extension | This engine |
| --- | --- |
| Included automatically into `Page` and `SiteController` | Include `Schedulable` and `ControllerScheduling` yourself |
| `Page.find_by_path(url, live)` scoping | `only_show_published Page` in the public controller |
| Dev host shows all pages | Override `show_unpublished_content?` |
| `<r:children>` Radius tag | `page.children` inside scheduled actions, or `page.children.published` |
| `rake radiant:extensions:scheduler:migrate` | `bin/rails generate radiant_scheduler:install` |

Existing `appears_on` / `expires_on` columns from the Radiant migration are
compatible: skip the generator if your `pages` table already has them.

## Development

```sh
bundle install
bundle exec rake test
```

Tests run against a small app in `test/dummy` with a `Page` model.

## Acknowledgments

Created by Sean Cribbs, September 2007. Thanks to Digital Pulp, Inc. for funding
the initial development of this extension as part of the Redken.com project.
