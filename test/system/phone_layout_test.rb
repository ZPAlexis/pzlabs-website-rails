require "application_system_test_case"

# Phones (emulated: a 320px screen, the narrowest, with overlaid scrollbars). A page wider than the screen makes the
# browser zoom out, so the whole page, its margins included, looks smaller.
class PhoneLayoutTest < ApplicationSystemTestCase
  PAGES = %w[
    /en /en/about /en/projects /en/projects/games /en/play /en/projects/acoelho /en/projects/jiko /en/projects/trofy
    /en/projects/n8n_whatsapp /en/projects/provenance_pipeline /en/projects/born_survivor /en/projects/flappy_astronaut
    /pt /pt/about /pt/play /pt/projects/acoelho /pt/projects/provenance_pipeline
  ].freeze

  def phone(width)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: width, height: 760, deviceScaleFactor: 2, mobile: true)
  end

  # How far the page runs past the screen, once it settles (a page's script may briefly widen it while it starts)
  def overflow_after_settling
    over = 0
    8.times do
      over = evaluate_script("document.documentElement.scrollWidth - document.documentElement.clientWidth")
      break if over <= 0
      sleep 0.2
    end
    over
  end

  test "no page is wider than a 320px phone" do
    phone(320)
    overflowing = PAGES.filter_map do |path|
      visit path
      over = overflow_after_settling
      "#{path} (+#{over}px)" if over > 0
    end
    assert_empty overflowing, "wider than the screen: #{overflowing.join(', ')}"
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "on a 390x664 phone (a 6.1-inch iPhone with Safari's bars showing), the homepage's hero buttons fit the first screen" do
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 390, height: 664, deviceScaleFactor: 3, mobile: true)
    visit root_url(locale: :en)
    bottom = evaluate_script("[...document.querySelectorAll('.home-hero .cta-button')].pop().getBoundingClientRect().bottom")
    assert_operator bottom, :<=, 664
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "About's location line keeps room to spare beside the photo, so it stays on one line" do
    [ 360, 390 ].each do |width|
      phone(width)
      visit about_url(locale: :en)
      spare = evaluate_script(<<~'JS')
        (() => {
          const main = document.querySelector('.about-hero-main');
          const room = document.querySelector('.about-hero-container').getBoundingClientRect().width -
            main.firstElementChild.getBoundingClientRect().width - parseFloat(getComputedStyle(main).gap);
          const line = [...document.querySelectorAll('.about-bio-title-container')].pop();
          const text = line.querySelector('.about-bio-title-text');
          const probe = document.createElement('span');
          const style = getComputedStyle(text);
          probe.style.cssText = `position:absolute;visibility:hidden;white-space:nowrap;font:${style.font};letter-spacing:${style.letterSpacing}`;
          probe.textContent = text.textContent.trim();
          document.body.appendChild(probe);
          const needed = line.firstElementChild.getBoundingClientRect().width + parseFloat(getComputedStyle(line).gap) +
            probe.getBoundingClientRect().width;
          probe.remove();
          return room - needed;
        })()
      JS
      assert_operator spare, :>=, 8, "#{width}px: only #{spare.round(1)}px to spare"
    end
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "Trofy's demo, a YouTube Short, plays in a vertical player" do
    phone(375)
    visit pages_trofy_url(locale: :en)
    size = evaluate_script("(() => { const r = document.querySelector('.post-video.vertical iframe').getBoundingClientRect(); " \
                           "return [r.width, r.height]; })()")
    assert_in_delta 9.0 / 16, size[0] / size[1], 0.01
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
