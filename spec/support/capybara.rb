require 'capybara/rspec'
require 'selenium-webdriver'
require 'tmpdir'

Capybara.register_driver :chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1280,1024')
  options.add_argument("--remote-debugging-port=0")
  options.add_argument("--user-data-dir=#{Dir.mktmpdir('chrome-user-data-')}")

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.configure do |config|
  if ENV['CI'] == 'true' || ENV['HEADLESS'] == 'true'
    config.default_driver = :chrome_headless
    config.javascript_driver = :chrome_headless
  else
    config.default_driver = :selenium_chrome
    config.javascript_driver = :selenium_chrome
  end

  config.default_max_wait_time = 15
  config.server = :puma, { Silent: true }
end

Selenium::WebDriver.logger.level = :error
