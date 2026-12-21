require "test_helper"

# The static error pages (public/*.html): the site's look without its stylesheets, so they work even when the app is
# down. Each shows the English message, then the Portuguese one beneath it.
class ErrorPagesTest < ActiveSupport::TestCase
  PAGES = {
    "404.html" => "404", "500.html" => "500", "422.html" => "422", "400.html" => "400",
    "406-unsupported-browser.html" => "406"
  }.freeze

  def page(file)
    Nokogiri::HTML5(Rails.root.join("public", file).read)
  end

  test "every error page shares one style block, and loads no script" do
    styles = PAGES.keys.map { |file| page(file).at_css("head style").text }
    assert_equal 1, styles.uniq.size
    PAGES.each_key { |file| assert_empty page(file).css("script"), file }
  end

  test "every error page shows its code, the English message, then the Portuguese one" do
    PAGES.each do |file, status|
      doc = page(file)
      assert_equal "en", doc.at_css("html")["lang"], file
      assert_equal "noindex", doc.at_css("meta[name=robots]")["content"], file
      assert_equal "/en", doc.at_css("header a.error-brand")["href"], file
      assert_equal "Error #{status}", doc.at_css(".error-code").text, file
      assert doc.at_css(".error-message h1").text.present?, file
      assert_equal "pt-BR", doc.at_css(".error-message.secondary")["lang"], file
      assert doc.at_css(".error-message.secondary h2").text.present?, file
    end
  end

  test "the error pages lead home in both languages, except the unsupported browser's, which the site would turn away" do
    (PAGES.keys - [ "406-unsupported-browser.html" ]).each do |file|
      assert_equal %w[/en /pt], page(file).css(".error-actions a").map { |a| a["href"] }, file
    end
    assert_empty page("406-unsupported-browser.html").css(".error-actions")
  end
end
