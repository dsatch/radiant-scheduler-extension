# Scheduler

Dates for the pages of a [Radiant CMS](https://github.com/radiant/radiant) site
to appear and to expire. It does what radiant-scheduler-extension 1.0.3 did,
written anew for Radiant on Rails 8, as the gem `radiant_scheduler`. The old
code is in `legacy/`.

    gem "radiant_scheduler", github: "dsatch/radiant-scheduler-extension", branch: "rails8"

Then copy and run its migration. On an upgraded site the two columns are there
already, with their dates, and it does nothing.

## Usage

A page has two more dates, under "More" in the page editor:

* **Appears on**: it's on the site from this day.
* **Expires on**: it's off the site from this day.

Either can be left empty. The page must be published as well. While it's off the
site it has no address, and nor do the pages below it, and no Radius tag lists
it. In the admin, and on the site's dev address, it's there as usual. Days begin
at midnight in the site's time zone.

A page that was on the site can be kept by browsers, and by a cache in front of
the site, for as long as Radiant's cache timeout allows (five minutes, unless
the site sets it).

### Or Radiant's own publishing date

Radiant also holds back a published page whose "Published On" is in the future.
Use that when it's all you need. Use "Appears on" when the page should show
another publishing date, and "Expires on" to take a page down.

## For developers

`Page.on_site` is the pages that are on the site today, or on a day given, and
`page.on_site?` asks one. `Page.with_published_only { ... }` keeps every look at
the pages table in its block to those, as in the old extension. They go by these
two dates only, not by a page's status.

## Tests

    bundle install
    bundle exec rake

## Acknowledgements

Sean Cribbs wrote the original. John Muhl, Marshal Linfoot and Benny Degezelle worked on it after that. Rails 8 version by Dean Satchell.
