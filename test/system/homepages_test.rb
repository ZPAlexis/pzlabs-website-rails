require "application_system_test_case"

class HomepagesTest < ApplicationSystemTestCase
  test "visiting the index" do
    visit root_url
    assert_current_path "/#{I18n.default_locale}"
    assert_selector "nav"
    assert_selector "footer"
  end

  test "on a phone, the header's menu opens the links and closes with Escape" do
    page.driver.browser.manage.window.resize_to(390, 844)
    visit root_url
    assert_no_selector "#site-menu .site-nav-link", visible: true

    find("button[aria-controls=site-menu]").click
    assert_selector "#site-menu .site-nav-link", count: 3, visible: true
    assert_selector "#site-menu a", text: "LinkedIn", visible: true

    find("body").send_keys(:escape)
    assert_no_selector "#site-menu .site-nav-link", visible: true

    find("button[aria-controls=site-menu]").click
    within("#site-menu") { click_on "About" }
    assert_current_path "/#{I18n.default_locale}/about"
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  test "the game cookie is set only once someone plays" do
    visit root_url
    assert_selector "h1"
    assert_nil game_cookie

    click_on I18n.t("footer.play_link")
    assert_current_path "/#{I18n.default_locale}/play"
    assert_selector ".cover-btn"
    assert_nil game_cookie

    find(".cover-btn").click
    assert_selector ".js-coin-summary:not(.hidden)"
    assert_text "1 / 3"
    assert wait_for_game_cookie, "expected the game cookie once a coin was collected"
  end

  private

  # The coin is recorded by a request that may still be in flight when the counter updates.
  def wait_for_game_cookie(timeout: Capybara.default_max_wait_time)
    deadline = Time.now + timeout
    cookie = game_cookie
    until cookie || Time.now > deadline
      sleep 0.1
      cookie = game_cookie
    end
    cookie
  end

  def game_cookie
    page.driver.browser.manage.cookie_named("pzlabs_client_id")
  rescue Selenium::WebDriver::Error::NoSuchCookieError
    nil
  end
end
