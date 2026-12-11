# The editing side: not scheduled, so editors can reach every page.
class Admin::PagesController < ApplicationController
  def edit
    @page = Page.find(params[:id])
  end

  def update
    @page = Page.find(params[:id])
    if @page.update(params.expect(page: [ :title, :appears_on, :expires_on ]))
      redirect_to edit_admin_page_path(@page)
    else
      render :edit, status: :unprocessable_entity
    end
  end
end
