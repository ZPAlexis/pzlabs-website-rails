require "application_system_test_case"

# The side index on case studies (logic/sideIndex.js): from 1440px wide, a box beside the content with the overview
# card's actions and contents, shown once the card has scrolled away, marking the current section. It replaces the
# floating section buttons there; narrower screens keep those.
class CaseStudyIndexTest < ApplicationSystemTestCase
  test "on wide screens the index follows the reader, marks the current section, and replaces the section buttons" do
    page.driver.browser.manage.window.resize_to(1500, 900)
    visit pages_provenance_pipeline_url(locale: :en)
    assert_no_selector ".post-side-index-box", visible: true

    page.execute_script("document.getElementById('results').scrollIntoView()")
    assert_selector ".post-side-index-box", visible: true
    within(".post-side-index") do
      assert_selector ".post-side-index-actions .cta-button", count: 2
      assert_selector ".post-contents-link.is-current[href='#results'][aria-current='location']"
      assert_selector ".post-contents-link.is-current", count: 1

      find(".post-contents-link[href='#plan']").click
      assert_selector ".post-contents-link.is-current[href='#plan']"
    end
    assert_no_selector ".js-next-section", visible: true
    assert_no_selector ".js-prev-section", visible: true
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  test "the last section counts as current once the page can't scroll further, and a page without actions has none" do
    page.driver.browser.manage.window.resize_to(1500, 900)
    visit pages_trofy_url(locale: :pt)
    page.execute_script("window.scrollTo(0, document.documentElement.scrollHeight)")
    assert_selector ".post-side-index .post-contents-link.is-current[href='#learnings']", visible: :all
    assert_no_selector ".post-side-index-actions", visible: :all
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  test "below 1440px wide there's no side index, and the floating section buttons stay" do
    page.driver.browser.manage.window.resize_to(1280, 900)
    visit pages_provenance_pipeline_url(locale: :en)
    page.execute_script("document.getElementById('results').scrollIntoView()")
    assert_selector ".js-next-section", visible: true
    assert_no_selector ".post-side-index", visible: true
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end
end
