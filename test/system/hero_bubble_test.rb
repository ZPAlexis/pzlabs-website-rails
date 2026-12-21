require "application_system_test_case"

# The homepage hero's speech bubble (logic/heroBubble.js). It always fits its text: it pops in empty and grows as the
# greeting types in; a click on the photo or the bubble erases the line (the bubble shrinking) and types the next; the
# lines loop. Lines run to two lines at most on the narrowest phone, and only the bubble changes size: nothing below
# it moves. Pressing the photo or the bubble shrinks both a little.
class HeroBubbleTest < ApplicationSystemTestCase
  # One line: a 24px line plus 10px of padding above and below; two lines: 68px
  ONE_LINE = 44
  TWO_LINES = 68

  # Records the bubble's size, and where the content below it sits, at every change of its text from the moment the
  # page loads (before logic/heroBubble.js starts)
  RECORDER = <<~JS.freeze
    window.__bubble = [];
    document.addEventListener('DOMContentLoaded', () => {
      const bubble = document.querySelector('.js-hero-bubble');
      const below = document.querySelector('.home-hero-heading');
      if (!bubble) return;
      new MutationObserver(() => {
        window.__bubble.push({ width: bubble.offsetWidth, height: bubble.offsetHeight,
                               below: below.getBoundingClientRect().top });
      }).observe(bubble, { childList: true, characterData: true, subtree: true });
    });
  JS

  def greeting(locale) = I18n.t("home.hero.bubble", locale: locale)
  def lines(locale) = I18n.t("home.hero.bubble_lines", locale: locale)

  # Settled: the text is all there, and the bubble fits it again (no height of its own, as while it eases)
  def assert_bubble(text)
    assert_selector ".js-hero-bubble:not([style*=height])", exact_text: text, wait: 5
  end

  def reduce_motion(on)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia",
      features: [ { name: "prefers-reduced-motion", value: on ? "reduce" : "" } ])
  end

  def scale_of(selector)
    evaluate_script("(() => { const t = getComputedStyle(document.querySelector('#{selector}')).transform; " \
                    "return t === 'none' ? 1 : new DOMMatrix(t).a; })()")
  end

  test "every line fits in two lines at 320px wide, in both languages, and nothing below the bubble moves" do
    page.driver.browser.manage.window.resize_to(320, 800)
    %i[en pt].each do |locale|
      visit root_url(locale: locale)
      assert_bubble greeting(locale)

      sizes = evaluate_script(<<~JS)
        (() => {
          const bubble = document.querySelector('.js-hero-bubble');
          const below = document.querySelector('.home-hero-heading');
          const row = document.querySelector('.js-hero-greeting');
          const lines = [bubble.textContent, ...JSON.parse(row.dataset.lines)];
          return lines.map((text) => {
            bubble.textContent = text;
            return { text, bubble: bubble.getBoundingClientRect().height,
                     row: row.getBoundingClientRect().height, below: below.getBoundingClientRect().top };
          });
        })()
      JS

      assert_equal lines(locale).size + 1, sizes.size
      sizes.each do |size|
        assert_operator size["bubble"], :<=, TWO_LINES + 0.5, "#{locale}: \"#{size["text"]}\" runs past two lines"
      end
      assert_equal 1, sizes.map { |size| size["row"].round }.uniq.size, "#{locale}: the photo's row changed height"
      assert_equal 1, sizes.map { |size| size["below"].round }.uniq.size, "#{locale}: the content below moved"
    end
  ensure
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  test "with motion, the bubble grows as the greeting types in, shrinks as a line erases, and grows with the next" do
    page.driver.browser.manage.window.resize_to(320, 800)
    recorder = page.driver.browser.execute_cdp("Page.addScriptToEvaluateOnNewDocument", source: RECORDER)["identifier"]
    visit root_url(locale: :en)
    assert_bubble greeting(:en)

    load = evaluate_script("window.__bubble.splice(0)")
    widths = load.map { |step| step["width"] }
    assert_operator widths.first, :<=, ONE_LINE, "expected the bubble to start empty"
    assert_equal widths.sort, widths, "expected the bubble only to grow as the greeting types in"
    assert_operator widths.last, :>, widths.first

    find(".home-hero-photo").click
    assert_bubble lines(:en).first
    click = evaluate_script("window.__bubble.splice(0)")
    assert_operator click.map { |step| step["width"] }.min, :<=, ONE_LINE, "expected the erase to empty the bubble"
    assert_equal TWO_LINES, click.last["height"], "expected the first line to end on two lines at 320px"

    assert_equal 1, (load + click).map { |step| step["below"].round }.uniq.size, "the content below moved"
  ensure
    page.driver.browser.execute_cdp("Page.removeScriptToEvaluateOnNewDocument", identifier: recorder) if recorder
    page.driver.browser.manage.window.resize_to(1400, 1400)
  end

  test "with motion off, each click on the photo or the bubble shows the next line whole, and they loop" do
    reduce_motion(true)
    visit root_url(locale: :pt)
    assert_bubble greeting(:pt)

    lines(:pt).each_with_index do |line, i|
      find(i.even? ? ".home-hero-photo" : ".js-hero-bubble").click
      assert_bubble line
    end
    find(".home-hero-photo").click
    assert_bubble greeting(:pt)
  ensure
    reduce_motion(false)
  end

  test "pressing the photo shrinks the photo and the bubble a little, and letting go brings them back" do
    visit root_url(locale: :en)
    assert_bubble greeting(:en)

    page.driver.browser.action.move_to(find(".home-hero-photo").native).click_and_hold.perform
    assert_selector ".js-hero-greeting.is-pressed"
    sleep 0.3
    assert_in_delta 0.95, scale_of(".home-hero-photo"), 0.005
    assert_in_delta 0.95, scale_of(".home-hero-bubble-container"), 0.005

    page.driver.browser.action.release.perform
    assert_no_selector ".js-hero-greeting.is-pressed"
    sleep 0.3
    assert_in_delta 1, scale_of(".home-hero-bubble-container"), 0.005
  end
end
