require "radiant/extension"

module RadiantScheduler
  # The scheduler extension as a Radiant extension (Rails engine): dates for a
  # page to appear on the site and to expire, in the page editor. Radiant's own
  # published_at only does the first.
  class Engine < Rails::Engine
    include Radiant::Extension

    extension_name "Scheduler"
    description    "Dates for pages to appear and expire."
    version        RadiantScheduler::VERSION
    url            "https://github.com/dsatch/radiant-scheduler-extension"

    FIELDS = "radiant_scheduler/page_dates"

    config.to_prepare do
      ::Page.include(ScheduledPages) unless ::Page < ScheduledPages
      edit = ::Radiant::AdminUI.instance.page.edit
      edit.add(:extended_metadata, FIELDS) unless edit.extended_metadata.include?(FIELDS)
    end
  end
end
