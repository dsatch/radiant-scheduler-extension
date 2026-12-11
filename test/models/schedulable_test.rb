require "test_helper"

class SchedulableTest < ActiveSupport::TestCase
  test "published scope returns exactly the pages inside their window" do
    assert_equal VISIBLE.map { pages(_1) }.sort_by(&:id), Page.published.order(:id).to_a
  end

  test "published scope accepts another day" do
    assert_includes Page.published(TODAY + 1), pages(:unappeared_blank_end)
    assert_includes Page.published(TODAY - 1), pages(:expires_today)
    assert_not_includes Page.published(TODAY + 1), pages(:visible)
  end

  test "published? agrees with the scope for every page" do
    Page.find_each do |page|
      assert_equal VISIBLE.include?(page.slug.underscore.to_sym), page.published?, page.title
    end
  end

  test "with_published_only hides scheduled-out pages from finds inside the block" do
    Page.with_published_only do
      VISIBLE.each { assert_equal pages(_1), Page.find_by(slug: pages(_1).slug) }
      INVISIBLE.each { assert_nil Page.find_by(slug: pages(_1).slug) }
    end
  end

  test "with_published_only also limits associations" do
    titles = Page.with_published_only { pages(:home).children.reload.map(&:title) }
    assert_includes titles, "Visible"
    assert_not_includes titles, "Expired"
    assert_not_includes titles, "Unappeared"
  end

  test "outside with_published_only every page can be found (dev mode)" do
    (VISIBLE + INVISIBLE).each { assert_equal pages(_1), Page.find_by(slug: pages(_1).slug) }
  end

  test "the scope does not leak out of the block, even after an exception" do
    assert_raises(RuntimeError) { Page.with_published_only { raise "boom" } }
    assert_equal pages(:expired), Page.find_by(slug: "expired")
  end

  test "the scope does not leak into other threads" do
    Page.with_published_only do
      found = Thread.new { Page.connection_pool.with_connection { Page.find_by(slug: "expired") } }.value
      assert_equal pages(:expired), found
    end
  end

  test "scheduled? is true when either date is set" do
    assert pages(:visible_blank_start).scheduled?
    assert pages(:visible_blank_end).scheduled?
    assert_not pages(:blank_schedule).scheduled?
  end

  test "expiration date must be after the publish date" do
    page = pages(:visible)
    page.expires_on = page.appears_on
    assert_not page.valid?
    assert_includes page.errors[:expires_on], "must be after the publish date"

    page.expires_on = nil
    assert page.valid?
  end
end
