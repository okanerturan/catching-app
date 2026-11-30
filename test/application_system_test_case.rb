require "test_helper"
require "capybara/selenium/driver"

# Chrome 158 rejects Storage.clearDataForOrigin with origin "*" ("* is not a valid URL"), which Capybara 3.40
# (the latest release) sends from ChromeDriver#reset! after every test. Clear the app server's origin instead,
# so cookies and storage still don't leak from one test into the next.
module ClearStorageForAppOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    origins = [ Capybara.app_host, Capybara.current_session.server&.base_url ].compact.uniq
    origins.each { |origin| super(cmd, params.merge(origin: origin)) }
    nil
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageForAppOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include SystemTestHelper

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
  end
end
