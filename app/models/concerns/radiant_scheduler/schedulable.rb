module RadiantScheduler
  # Adds publish ("appears on") and expiry ("expires on") dates to a model.
  #
  #   class Page < ApplicationRecord
  #     include RadiantScheduler::Schedulable
  #   end
  #
  # The table needs two nullable date columns, +appears_on+ and +expires_on+;
  # `rails generate radiant_scheduler:install [table]` adds them. A record is
  # published on a given day when it has appeared (blank or on/before that
  # day) and has not yet expired (blank or after that day): it is visible on
  # its +appears_on+ date and hidden from its +expires_on+ date onwards.
  module Schedulable
    extend ActiveSupport::Concern

    included do
      scope :published, ->(on = Date.current) {
        appears = arel_table[:appears_on]
        expires = arel_table[:expires_on]
        where(appears.eq(nil).or(appears.lteq(on)))
          .where(expires.eq(nil).or(expires.gt(on)))
      }

      validate :expires_on_after_appears_on
    end

    class_methods do
      # Runs the block with every query on this model limited to published
      # records, as the Radiant extension did for the live site. That
      # includes association queries such as page.children (all_queries),
      # and also updates and deletes of records of this model made inside the
      # block. The scope applies only to this thread and only inside the block.
      def with_published_only(on = Date.current, &block)
        published(on).scoping(all_queries: true, &block)
      end
    end

    def published?(on = Date.current)
      (appears_on.nil? || appears_on <= on) && (expires_on.nil? || expires_on > on)
    end

    def scheduled?
      appears_on.present? || expires_on.present?
    end

    private

    def expires_on_after_appears_on
      return if appears_on.blank? || expires_on.blank? || expires_on > appears_on

      errors.add(:expires_on, :after_appears_on, message: "must be after the publish date")
    end
  end
end
