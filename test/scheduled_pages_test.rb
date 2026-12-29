require "test_helper"

class ScheduledPagesTest < ActiveSupport::TestCase
  # Those that are on the site today, and those that aren't.
  ON  = { "always" => [nil, nil], "between" => [-1, 1], "today" => [0, nil], "started" => [-1, nil], "ending" => [nil, 1] }.freeze
  OFF = { "expired" => [-2, -1], "ends today" => [nil, 0], "ended" => [nil, -1], "coming" => [1, 2], "future" => [1, nil] }.freeze

  setup do
    @home = page("Home")
    @pages = ON.merge(OFF).to_h do |title, dates|
      appears, expires = dates.map { _1 && Date.current + _1 }
      [title, page(title, parent: @home).tap { |made| made.update!(appears_on: appears, expires_on: expires) }]
    end
    @all = @pages.keys.sort.join(" ")
    @on = ON.keys.sort.join(" ")
  end

  def on_dev(page, text)
    page = Page.find(page.id)
    page.request = ActionDispatch::TestRequest.create("HTTP_HOST" => "dev.example.com")
    page.send(:parse, text)
  end

  test "which are on the site" do
    assert_equal ON.keys.sort, (Page.on_site - [@home]).map(&:title).sort
    assert_equal ON.keys.sort, @pages.values.select(&:on_site?).map(&:title).sort
    assert_equal %w[expired], [@pages["expired"]].select { _1.on_site?(Date.current - 2) }.map(&:title)
  end

  test "finding a page by its address" do
    @pages.each do |title, page|
      assert (ON.key?(title) ? page : nil) == Page.find_by_path(page.path), title
      assert_equal page, Page.find_by_path(page.path, false), title
      below = page("below", parent: page)
      assert (ON.key?(title) ? below : nil) == Page.find_by_path(below.path), "below #{title}"
    end
  end

  test "tags leave the others out, except on the dev site" do
    each = "<r:children:each by=\"title\"><r:title /><r:unless_last> </r:unless_last></r:children:each>"
    assert_equal @on, render_tags(@home, each)
    assert_equal @all, on_dev(@home, each)
    assert_equal ON.size.to_s, render_tags(@home, "<r:children:count />")
    assert_equal "", render_tags(@home, '<r:find path="/expired"><r:title /></r:find>')
    # As on Radiant's own dev site, where r:find only finds published pages.
    assert_equal "", on_dev(@home, '<r:find path="/expired"><r:title /></r:find>')
    @pages["always"].update!(parts_attributes: [{ name: "body", content: each.sub("by", "status=\"all\" by") }])
    page("expired child", parent: @pages["always"]).update!(expires_on: Date.current)
    assert_equal "", render_tags(@home, '<r:find path="/always"><r:content /></r:find>')
  end

  test "a page's parent, and a page in an email, which has no request" do
    below = page("below", parent: @pages["always"])
    assert_equal "always", render_tags(below, "<r:parent><r:title /></r:parent>")
    home = Page.find(@home.id)
    assert_equal ON.size.to_s, home.send(:parse, "<r:children:count />")
  end

  test "only while a page is found or drawn" do
    Page.find_by_path("/expired")
    render_tags(@home, "<r:children:count />")
    assert_raises(StandardError) { render_tags(@home, "<r:nothing />") }
    assert_equal @pages.size, @home.children.count
    assert_equal @pages.size, Page.find(@home.id).children.to_a.size
    @pages["expired"].update!(title: "Still editable")
    assert_equal "Still editable", @pages["expired"].reload.title
  end

  test "days are the site's own" do
    # 10pm on 24 December in London is 11am on the 25th in Wellington. Next
    # year's, so that the pages have been published by then.
    eve = Time.utc(Date.current.year + 1, 12, 24, 22)
    travel_to eve do
      @pages["always"].update!(appears_on: eve.to_date + 1)
      Time.use_zone("Wellington") { assert Page.find_by_path("/always") }
      Time.use_zone("London") { assert_nil Page.find_by_path("/always") }
    end
  end
end
