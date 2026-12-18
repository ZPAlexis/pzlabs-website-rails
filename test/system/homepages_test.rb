require "application_system_test_case"

class HomepagesTest < ApplicationSystemTestCase
  test "visiting the index" do
    visit root_url
    assert_current_path "/#{I18n.default_locale}"
    assert_selector "nav"
    assert_selector "footer"
  end

  test "the contact email and WhatsApp are put together in the browser, on the homepage and About" do
    visit root_url
    address = PagesHelper::CONTACT_EMAIL.values_at(:user, :domain).join("@")
    whatsapp = "https://wa.me/#{PagesHelper::CONTACT_WHATSAPP}"
    within("#contact") do
      assert_selector "a.home-contact-address[href='mailto:#{address}']", text: address
      assert_selector "a[href='#{whatsapp}']", text: "WhatsApp"
    end

    visit about_url(locale: I18n.default_locale)
    assert_selector "button[data-target='#{whatsapp}']", count: 2, visible: :all
    assert_selector "button[data-target='mailto:#{address}']", count: 2, visible: :all
  end

  test "on desktop the capabilities stand still, all in view" do
    visit root_url
    assert_selector ".tag-marquee-static .stack-tag", count: 9, visible: true
    assert_no_selector ".tag-marquee.is-live"
    assert_no_selector ".tag-marquee-rows", visible: true
  end

  test "on a phone the capabilities are two rows that drift once the visitor scrolls, follow a swipe, and stop on a tap" do
    page.driver.browser.manage.window.resize_to(390, 844)
    visit root_url
    assert_selector ".tag-marquee.is-live .tag-marquee-window", count: 2, visible: true

    start = marquee_offset
    sleep 0.4
    assert_in_delta start, marquee_offset, 0.5, "expected the rows to wait for a scroll"

    page.execute_script("window.scrollBy(0, 40)")
    sleep 0.5
    assert_operator marquee_offset, :>, start, "expected the rows to drift right once scrolled"

    before = marquee_offset
    row = first(".tag-marquee-window").native
    page.driver.browser.action.move_to(row).click_and_hold
      .move_by(40, 0).move_by(40, 0).move_by(40, 0).release.perform
    assert_operator marquee_offset, :>, before + 80, "expected the row to follow the swipe"

    first(".tag-marquee-window").click
    assert_selector ".tag-marquee.is-paused"
    first(".tag-marquee-window").click
    assert_no_selector ".tag-marquee.is-paused"
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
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

  # How far the first row of capabilities is moved sideways, in px
  def marquee_offset
    page.evaluate_script("new DOMMatrix(getComputedStyle(document.querySelector('.tag-marquee-track')).transform).m41")
  end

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
