require "test_helper"
require "capybara/selenium/driver"

# Chrome 158 rejects the "*" origin Capybara 3.40 sends to Storage.clearDataForOrigin
# on reset (teamcapybara/capybara#2865). Remove once a Capybara release fixes it.
module ChromeResetWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    origin = Capybara.current_session.server_url
    super(cmd, params.merge(origin: origin)) if origin
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |driver_option|
    driver_option.add_argument("--no-sandbox")
    driver_option.add_argument("--disable-dev-shm-usage")
    driver_option.add_argument("--disable-gpu")
  end
end
