module RadiantScheduler
  # In ::Page. On the live site a page is there from the day in appears_on
  # until the day before expires_on; without a date, there's no limit. Days
  # are the site's own, in its time zone. On the dev site, and in the admin,
  # every page is there.
  #
  # While Radiant finds a page for the live site, and while it draws one, each
  # look at the pages table leaves out the pages that aren't there: so they
  # have no address, and nor do those below them, and no tag lists them.
  module ScheduledPages
    extend ActiveSupport::Concern

    included do
      scope :on_site, lambda { |day = Date.current|
        where(arel_table[:appears_on].eq(nil).or(arel_table[:appears_on].lteq(day)))
          .where(arel_table[:expires_on].eq(nil).or(arel_table[:expires_on].gt(day)))
      }
      singleton_class.prepend Finding
      prepend Drawing
    end

    thread_mattr_accessor :on_site_only

    class_methods do
      # Within the block, only the pages that are on the site today can be
      # found, through associations such as page.children too.
      def with_published_only(&block)
        return yield if ScheduledPages.on_site_only

        begin
          ScheduledPages.on_site_only = true
          on_site.scoping(all_queries: true, &block)
        ensure
          ScheduledPages.on_site_only = false
        end
      end
    end

    module Finding
      def find_by_path(path, live = true)
        live ? with_published_only { super } : super
      end
    end

    module Drawing
      private

      # Everything with Radius tags in it comes through here: a layout, a part
      # or a snippet, on the site or in an email.
      def parse(text)
        dev?(request) ? super : self.class.base_class.with_published_only { super }
      end
    end

    def on_site?(day = Date.current)
      (appears_on.nil? || appears_on <= day) && (expires_on.nil? || expires_on > day)
    end
  end
end
