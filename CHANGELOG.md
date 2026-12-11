# Changelog

## 2.0.0 (unreleased)

Rewritten as a Rails engine for Ruby 3.3+ and Rails 8.0/8.1. It no longer
depends on Radiant CMS, which never supported modern Rails.

- New gem name: `radiant_scheduler` (was `radiant-scheduler-extension`).
- `RadiantScheduler::Schedulable` model concern replaces the patch to Radiant's
  `Page`: adds a `published` scope, `published?`, `scheduled?`,
  `with_published_only { ... }`, and a check that the expiration date is after
  the publish date (new).
- `RadiantScheduler::ControllerScheduling` replaces the `SiteController`
  around filter: `only_show_published Page`, with a `show_unpublished_content?`
  hook in place of Radiant's dev host.
- Form partial `radiant_scheduler/fields` uses HTML date inputs in place of
  the HAML admin partial and LowPro date picker.
- `rails generate radiant_scheduler:install [table]` replaces the numbered
  extension migration and Radiant rake tasks.
- Removed the Radius `<r:children>` tag override (Radiant only); in views,
  `page.children` is limited to published pages inside scheduled actions.
- Uses `Date.current`, so the app's time zone decides when "today" starts.
- Tests moved from RSpec/Cucumber on a Radiant install to Minitest with a
  bundled dummy app.

## 1.0.3 and earlier

Radiant CMS extension by Sean Cribbs, with the nzffa fix (858f287) that
removed a flaky guard around the published-only scope.
