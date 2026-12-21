require "application_system_test_case"

class HomepagesTest < ApplicationSystemTestCase
  test "visiting the index" do
    visit root_url
    assert_current_path "/#{I18n.default_locale}"
    assert_selector "nav"
    assert_selector "footer"
  end

  # A press (pointerdown) puts a link together, as a click would; clicking WhatsApp or a mailto: link for real
  # would open the app
  PRESS_CONTACT_LINKS = "document.querySelectorAll('a[data-email-user], a[data-whatsapp]')" \
    ".forEach((a) => a.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true })))".freeze

  test "the contact email and WhatsApp are put together only once someone clicks them, never from the keyboard" do
    address = PagesHelper.contact.values_at(:email_user, :email_domain).join("@")
    whatsapp = "https://wa.me/#{PagesHelper.contact[:whatsapp]}"
    unassembled = "a[href^='mailto:'], a[href^='https://wa.me']"

    visit root_url
    assert_no_selector unassembled, visible: :all
    within("#contact") do
      assert_no_text address
      find("a.home-contact-address").send_keys(:enter)
      assert_no_text address
      assert_no_selector unassembled, visible: :all

      # One click opens the mail app and shows the address. The test notes whether anything held the link back,
      # then holds it back itself, so the browser doesn't hand the mailto: link to the system
      page.execute_script("document.addEventListener('click', (e) => { window.__held = e.defaultPrevented; e.preventDefault(); })")
      find("a.home-contact-address").click
      assert_selector "a.home-contact-address[href='mailto:#{address}']", text: address
      assert_equal false, evaluate_script("window.__held")
    end
    page.execute_script(PRESS_CONTACT_LINKS)
    assert_selector "#contact a[href='#{whatsapp}'][target=_blank]", text: "WhatsApp"

    [ about_url(locale: I18n.default_locale), pages_provenance_pipeline_url(locale: :pt) ].each do |url|
      visit url
      assert_no_selector unassembled, visible: :all
      page.execute_script(PRESS_CONTACT_LINKS)
      count = url.include?("about") ? 2 : 1
      assert_selector "a[href='mailto:#{address}']", count: count, visible: :all
      assert_selector "a[href='#{whatsapp}'][target=_blank]", count: count, visible: :all
    end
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

  test "on a phone, About's cards (focus areas, tools, interests) stay 20px apart, so their rings never touch" do
    page.driver.browser.manage.window.resize_to(375, 800)
    visit about_url(locale: I18n.default_locale)
    gaps = evaluate_script(<<~JS)
      [...document.querySelectorAll('.about-skills-cards-container')].flatMap((container) => {
        const cards = [...container.children].map((card) => card.getBoundingClientRect());
        return cards.slice(1).map((card, i) => Math.round(card.top - cards[i].bottom));
      })
    JS
    assert_operator gaps.size, :>, 20
    assert_equal [ 20 ], gaps.uniq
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
