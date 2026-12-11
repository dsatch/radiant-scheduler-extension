module RadiantScheduler
  # Hides unpublished records from a controller's actions, the way the Radiant
  # extension wrapped SiteController on the live site.
  #
  #   class PagesController < ApplicationController
  #     include RadiantScheduler::ControllerScheduling
  #     only_show_published Page
  #   end
  #
  # Inside those actions every query on Page (Page.find, page.children, ...)
  # only returns published pages, so an expired or not-yet-published page
  # raises ActiveRecord::RecordNotFound and renders a 404.
  #
  # Editors usually need to preview scheduled content. Radiant did that on its
  # "dev" host; here, override #show_unpublished_content? to decide:
  #
  #   private
  #
  #   def show_unpublished_content?
  #     Current.user&.editor? || request.host.start_with?("dev.")
  #   end
  module ControllerScheduling
    extend ActiveSupport::Concern

    class_methods do
      # models  - one or more Schedulable classes, or their names as strings
      #           (strings are looked up on each request, so code reloading works).
      # options - passed to around_action, e.g. only: [:show], if: :live?
      def only_show_published(*models, **options)
        raise ArgumentError, "only_show_published needs at least one model" if models.empty?

        around_action(**options) do |controller, action|
          controller.send(:with_scheduled_content_hidden, models, &action)
        end
      end
    end

    private

    # Override in the host controller to let editors see unpublished records.
    def show_unpublished_content?
      false
    end

    def with_scheduled_content_hidden(models, &action)
      return action.call if show_unpublished_content?

      models
        .map { |model| model.is_a?(String) ? model.constantize : model }
        .reverse
        .reduce(action) { |inner, model| -> { model.with_published_only(&inner) } }
        .call
    end
  end
end
