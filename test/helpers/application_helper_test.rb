require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "a page with no title of its own falls back to the default" do
    assert_equal I18n.t("meta.default_title"), page_title
  end

  test "a title set by the page wins over the default" do
    content_for(:title, "Its own title")
    assert_equal "Its own title", page_title
  end
end
