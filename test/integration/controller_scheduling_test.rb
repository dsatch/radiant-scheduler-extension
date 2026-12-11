require "test_helper"

class ControllerSchedulingTest < ActionDispatch::IntegrationTest
  test "live site renders published pages" do
    VISIBLE.each do |name|
      get page_path(pages(name).slug)
      assert_response :success, pages(name).title
    end
  end

  test "live site returns 404 for pages outside their window" do
    INVISIBLE.each do |name|
      get page_path(pages(name).slug)
      assert_response :not_found, pages(name).title
    end
  end

  test "live site lists only published children" do
    get page_path("home")
    assert_select "li", text: "Visible"
    assert_select "li", text: "Expired", count: 0
    assert_select "li", text: "Unappeared", count: 0
  end

  test "dev host shows every page, as Radiant's dev mode did" do
    host! "dev.example.com"
    (VISIBLE + INVISIBLE).each do |name|
      get page_path(pages(name).slug)
      assert_response :success, pages(name).title
    end

    get page_path("home")
    assert_select "li", text: "Expired"
    assert_select "li", text: "Unappeared"
  end
end

class OnlyShowPublishedTest < ActiveSupport::TestCase
  test "needs at least one model" do
    error = assert_raises(ArgumentError) do
      Class.new(ActionController::Base) do
        include RadiantScheduler::ControllerScheduling
        only_show_published
      end
    end
    assert_match "at least one model", error.message
  end
end
