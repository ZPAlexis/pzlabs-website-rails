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
