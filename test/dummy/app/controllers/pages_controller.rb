# The public site: scheduled pages are hidden unless the request comes in on
# the "dev." host, mirroring Radiant's dev/preview mode.
class PagesController < ApplicationController
  include RadiantScheduler::ControllerScheduling

  only_show_published Page

  def show
    @page = Page.find_by!(slug: params[:slug])
  end

  private

  def show_unpublished_content?
    request.host.start_with?("dev.")
  end
end
