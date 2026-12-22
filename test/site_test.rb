require "test_helper"

class SiteTest < ActionDispatch::IntegrationTest
  setup do
    @home = page("Home", body: "<r:children:each><r:title /> </r:children:each>")
    @page = page("News", parent: @home, body: "Some news")
  end

  def scheduled(appears, expires) = @page.update!(appears_on: appears, expires_on: expires)

  test "a visitor, on and off the site" do
    get "/news"
    assert_equal [200, "Some news"], [response.status, response.body]
    scheduled(nil, Date.current)
    get "/news"
    assert_response :not_found
    get "/"
    assert_equal "", response.body
    host! "dev.example.com"
    get "/news"
    assert_equal [200, "Some news"], [response.status, response.body]
  end

  test "Radiant's own scheduled pages still come up" do
    @page.update!(published_at: 1.hour.from_now)
    scheduled(nil, 5.days.from_now)
    assert @page.scheduled?
    get "/news"
    assert_response :not_found
    travel 2.hours do
      get "/"
      get "/news"
      assert_response :success
    end
  end

  test "a site's own not found page" do
    page("Not here", parent: @home, class_name: "FileNotFoundPage", body: "Nothing here")
    scheduled(1.day.from_now, nil)
    get "/news"
    assert_equal [404, "Nothing here"], [response.status, response.body]
  end

  test "the dates in the page editor" do
    scheduled(Date.current, nil)
    admin_sign_in
    get "/admin/pages/#{@page.id}/edit"
    assert_response :success
    assert_select "table.fieldset input[type=date][name='page[appears_on]'][value='#{Date.current.iso8601}']"
    assert_select "table.fieldset input[type=date][name='page[expires_on]']:not([value])"
    assert_select "label[for=page_expires_on]", text: "Expires on"
    patch "/admin/pages/#{@page.id}", params: { page: { appears_on: "", expires_on: "2020-01-31" } }
    assert_equal [nil, Date.new(2020, 1, 31)], @page.reload.then { [_1.appears_on, _1.expires_on] }
    get "/admin/pages"
    assert_select "tr.page .title", text: "News"
    get "/admin/pages/#{@page.id}/edit"
    assert_response :success
  end
end
