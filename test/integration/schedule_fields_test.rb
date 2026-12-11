require "test_helper"

class ScheduleFieldsTest < ActionDispatch::IntegrationTest
  test "edit form renders the scheduler date fields with current values" do
    get edit_admin_page_path(pages(:visible))
    assert_response :success
    assert_select "fieldset.radiant-scheduler legend", "Scheduler"
    assert_select "label[for=page_appears_on]", "Publish date"
    assert_select "input[type=date][name='page[appears_on]'][value='2026-06-14']"
    assert_select "label[for=page_expires_on]", "Expiration date"
    assert_select "input[type=date][name='page[expires_on]'][value='2026-06-16']"
  end

  test "admin can reach unpublished pages and change their dates" do
    page = pages(:expired)
    patch admin_page_path(page), params: { page: { appears_on: "", expires_on: "2026-07-01" } }
    assert_redirected_to edit_admin_page_path(page)
    assert page.reload.published?
  end

  test "invalid date range is rejected" do
    patch admin_page_path(pages(:visible)), params: { page: { appears_on: "2026-06-20", expires_on: "2026-06-10" } }
    assert_response :unprocessable_entity
  end
end
