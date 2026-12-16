require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should redirect from root to localized path" do
    get root_url
    assert_response :redirect
    assert_redirected_to "/#{I18n.default_locale}"
  end

  test "should get index with locale" do
    get root_url(locale: I18n.default_locale)
    assert_response :success
  end

  test "should get about" do
    get about_url
    assert_response :success
  end

  test "should get born_survivor" do
    get pages_born_survivor_url
    assert_response :success
  end

  test "should get dev" do
    get dev_url
    assert_response :success
  end

  test "should get flappy_astronaut" do
    get pages_flappy_astronaut_url
    assert_response :success
  end

  test "should get projects" do
    get projects_url
    assert_response :success
  end

  test "should get trofy" do
    get pages_trofy_url
    assert_response :success
  end

  test "about sets the English title, lang and link preview tags" do
    get about_url(locale: :en)
    assert_response :success
    assert_select "html[lang=?]", "en"
    assert_select "title", "About | Alexis Coelho"
    assert_select "meta[property='og:title'][content=?]", "About | Alexis Coelho"
    assert_select "meta[property='og:description'][content=?]", I18n.t("meta.description", locale: :en)
    assert_select "meta[property='og:url'][content$=?]", "/en/about"
    assert_select "meta[property='og:locale'][content=?]", "en_US"
    assert_select "meta[property='og:locale:alternate'][content=?]", "pt_BR"
    assert_select "meta[property='og:image']" do |tags|
      assert_match %r{\Ahttps?://[^/]+/assets/og/default-\w+\.png\z}, tags.first["content"]
    end
    assert_select "meta[name='twitter:card'][content=?]", "summary_large_image"
  end

  test "about sets the Portuguese title, lang and locale tags" do
    get about_url(locale: :pt)
    assert_response :success
    assert_select "html[lang=?]", "pt-BR"
    assert_select "title", "Sobre | Alexis Coelho"
    assert_select "meta[property='og:locale'][content=?]", "pt_BR"
    assert_select "meta[property='og:locale:alternate'][content=?]", "en_US"
  end

  test "a project page uses its own title and description" do
    get pages_jiko_url(locale: :en)
    assert_response :success
    assert_select "title", "JIKO | Alexis Coelho"
    assert_select "meta[name='description'][content=?]", I18n.t("meta.pages.jiko.description", locale: :en)
  end

  test "a page with no title of its own falls back to the default" do
    get dev_url(locale: :en)
    assert_response :success
    assert_select "title", "Alexis Coelho"
  end

  test "provenance pipeline renders in English with its banner as the link preview image" do
    get pages_provenance_pipeline_url(locale: :en)
    assert_response :success
    assert_select "title", "Provenance Pipeline | Alexis Coelho"
    assert_select "meta[property='og:description'][content=?]", I18n.t("projects.provenance_pipeline_project_description", locale: :en)
    assert_select "meta[property='og:image']" do |tags|
      assert_match %r{/assets/projects/provenance_pipeline/provenance_pipeline_banner-\w+\.png\z}, tags.first["content"]
    end
    assert_select "h1 + p.post-text", I18n.t("portfolio.provenance_pipeline.subtitle", locale: :en)
    assert_select "table.post-table", 2
    assert_select "table.post-table tbody tr", 18
    assert_select ".post-result-card", 6
    assert_select "img.js-zoomable-image, .post-image-placeholder", 10
    assert_select ".translation_missing", 0
  end

  test "provenance pipeline links to the repo's docs, in a new tab" do
    repo = "https://github.com/ZPAlexis/provenance-pipeline"
    get pages_provenance_pipeline_url(locale: :pt)
    assert_response :success
    assert_select "a.post-code-link[href^='#{repo}/blob/main/']", 7
    assert_select "a.post-code-link[href^='http']:not([target='_blank'][rel='noopener'])", 0
    assert_select "a.post-code-link[href^='mailto:']", 1
    assert_select "a.post-code-link[href^='https://www.linkedin.com/'], a.post-code-link[href^='https://wa.me/']", 2
    assert_select "button.doc-button[data-target^='#{repo}'][data-new-tab='true']", 8
    assert_select "button.doc-button .doc-button-path", text: "docs/install.md:"
    assert_select "button.doc-button .doc-button-path", text: "docs/build-stages.md:"
  end

  test "provenance pipeline keeps how I built it under the project plan, without its own heading" do
    get pages_provenance_pipeline_url(locale: :en)
    assert_response :success
    assert_select "#how-built", 0
    assert_select "#plan ~ .post-quote-box.titled .post-text-title", I18n.t("portfolio.provenance_pipeline.how_built_heading", locale: :en)
    assert_select ".post-result-card .post-result-part", 5
  end

  test "provenance pipeline shows the live demo: its buttons, the video and the screenshots" do
    demo = "https://provenance.pzlabs.tech"
    get pages_provenance_pipeline_url(locale: :en)
    assert_response :success
    assert_select "button.post-cta-button[data-target=?][data-new-tab='true']", demo, 2
    assert_select "a.post-code-link[href=?][target='_blank']", demo, 1
    assert_select ".stack-tag", text: "Docker"
    assert_select "a[href='#see-it']", 1
    assert_select "a[href='#status']", 1
    assert_select "#next", 0
    assert_select "#see-it ~ video[controls][playsinline][preload='none']" do |videos|
      assert_match %r{/assets/projects/provenance_pipeline/provenance_pipeline_demo-\w+\.mp4\z}, videos.first["src"]
      assert_match %r{/assets/projects/provenance_pipeline/provenance_pipeline_demo_poster-\w+\.webp\z}, videos.first["poster"]
    end
    assert_select "#see-it ~ img.js-zoomable-image[src*='/screenshots/']", 4
    assert_select "#status ~ button.post-cta-button", 1
  end

  test "provenance pipeline renders in Portuguese" do
    get pages_provenance_pipeline_url(locale: :pt)
    assert_response :success
    assert_select "html[lang=?]", "pt-BR"
    assert_select "h1 + p.post-text", I18n.t("portfolio.provenance_pipeline.subtitle", locale: :pt)
    assert_select ".translation_missing", 0
  end

  test "provenance pipeline has the same keys in English and Portuguese" do
    flatten = ->(hash, prefix = nil) do
      hash.flat_map do |key, value|
        path = [ prefix, key ].compact.join(".")
        value.is_a?(Hash) ? flatten.call(value, path) : [ path ]
      end
    end
    en = flatten.call(I18n.t("portfolio.provenance_pipeline", locale: :en)).sort
    pt = flatten.call(I18n.t("portfolio.provenance_pipeline", locale: :pt)).sort
    assert_equal en, pt
  end

  test "the projects list starts with provenance pipeline, linking to its page and repo" do
    get projects_url(locale: :pt)
    assert_response :success
    assert_select ".project-container:first-child .project-title-text", "Provenance Pipeline"
    assert_select ".project-container:first-child a.project-card-link[href=?]", "/pt/projects/provenance_pipeline"
    assert_select ".project-container:first-child a.project-secondary-link[href=?][target=_blank][aria-label=?]",
      "https://github.com/ZPAlexis/provenance-pipeline", "Ver o código no GitHub"
    assert_select ".project-secondary-link[href^='https://github.com/ZPAlexis/'][target=_blank]", 3
    assert_select ".project-secondary-link[href=?][aria-label=?]", "https://gojiko.app", "Abrir o app JIKO"

    get games_url(locale: :en)
    assert_select ".project-secondary-link[href^='https://github.com/ZPAlexis/']", 2
  end

  test "about links to provenance pipeline in its own locale" do
    get about_url(locale: :pt)
    assert_response :success
    assert_select "a.project-card-link[href=?]", "/pt/projects/provenance_pipeline"
    assert_select "#ai ~ p.about-text-description", text: I18n.t("about.ai_4", locale: :pt)
  end

  test "the header names Alexis, links to Projects, About and Contact, and switches language" do
    get about_url(locale: :pt)
    assert_response :success
    assert_select "header .site-nav-name[href=?]", "/pt", text: "Alexis Coelho"
    assert_select "header .site-nav-link[href=?]", "/pt/projects", text: "Projetos"
    assert_select "header .site-nav-link[href=?][aria-current=page]", "/pt/about", text: "Sobre"
    assert_select "header .site-nav-link[href=?]", "/pt#contact", text: "Contato"
    assert_select "header .lang-switch-link[href=?]", "/en/about", text: "EN"
    assert_select "header .lang-switch-link[href=?][aria-current=true]", "/pt/about", text: "PT"
    assert_select "header a[href=?][target=_blank][rel=noopener]", "https://www.linkedin.com/in/coelhoalexis/", text: "LinkedIn"
    assert_select "header a.site-nav-github[href=?][target=_blank][rel=noopener][aria-label=?]", "https://github.com/ZPAlexis", "GitHub"
  end

  test "the header's menu button controls the links, GitHub and LinkedIn, with no bottom bar" do
    get root_url(locale: :en)
    assert_response :success
    assert_select "header button.js-site-menu-toggle[aria-controls=site-menu][aria-expanded=false][aria-label=?]", "Menu"
    assert_select "header #site-menu .site-nav-link", 3
    assert_select "header #site-menu a[href=?]", "https://www.linkedin.com/in/coelhoalexis/"
    assert_select "header #site-menu a[href=?]", "https://github.com/ZPAlexis"
    assert_select "header .site-nav-actions .lang-switch", 1
    assert_select "header #site-menu .lang-switch", 0
    assert_select ".mobile-nav", 0
  end

  test "the homepage keeps its non-game sections, with no coin game and a contact anchor" do
    get root_url(locale: :en)
    assert_response :success
    assert_select "h1", 1
    assert_select ".about-focus-container", 3
    assert_select ".project-container", minimum: 6
    assert_select "#contact"
    assert_select ".cover-btn, .play-button, .js-coin-summary, .js-summary-menu-overlay, .game-analytics-section", 0
    assert_select ".js-cover-text, .auto-text-container", 0
  end

  test "the footer says how the site was built on every page, and links to the coin game except on /play" do
    get root_url(locale: :en)
    assert_select "footer .footer-play", text: /#{Regexp.escape(I18n.t("footer.play_text", locale: :en))}/
    assert_select "footer a.footer-play-link[href=?]", "/en/play"

    get play_url(locale: :pt)
    assert_select "footer .footer-play", text: /#{Regexp.escape(I18n.t("footer.play_text", locale: :pt))}/
    assert_select "footer .footer-play-line", 0
    assert_select "footer a.footer-play-link", 0
  end

  test "the footer links to this project's page and its source code, in each language" do
    get root_url(locale: :pt)
    assert_select "footer a[href=?]", "/pt/projects/acoelho", text: "Sobre este projeto"
    assert_select "footer a[href=?][target=_blank]", "https://github.com/ZPAlexis/pzlabs-website-rails", text: "Código-fonte no GitHub"
    assert_select "footer", text: /Desenvolvido por|Developed by/, count: 0
  end

  test "play holds the coin game, with its counter just below the header" do
    get play_url(locale: :en)
    assert_response :success
    assert_select "title", "Coin game | Alexis Coelho"
    assert_select "body.play-page"
    assert_select "h1.play-title", I18n.t("play.title", locale: :en)
    assert_select ".play-intro", I18n.t("play.intro", locale: :en)
    assert_select ".site-subbar .js-coin-summary", 1
    assert_select "header .js-coin-summary", 0
    assert_select ".cover-btn", 1
    assert_select ".fill-bar-section .play-button", 1
    assert_select ".rock-paper-scissors-section .play-button", 3
    assert_select ".game-analytics-section .api-total-coins", 1
    assert_select ".js-summary-menu-overlay", 1
    assert_select ".translation_missing", 0
  end

  test "play renders in Portuguese" do
    get play_url(locale: :pt)
    assert_response :success
    assert_select "html[lang=?]", "pt-BR"
    assert_select "h1.play-title", "Jogo da moeda"
    assert_select ".translation_missing", 0
  end

  test "the coin counter appears only on /play" do
    [ root_url(locale: :en), about_url(locale: :en), projects_url(locale: :en), pages_provenance_pipeline_url(locale: :en) ].each do |url|
      get url
      assert_select ".js-coin-summary", 0, "expected no coin counter on #{url}"
    end
  end

  test "about's coin game button opens the game on /play" do
    get about_url(locale: :en)
    assert_select "button[data-target=?]", "/en/play?openSummary=true"
  end

  test "pages set no game cookie: only playing does" do
    [ root_url(locale: :en), play_url(locale: :en), pages_acoelho_url(locale: :en) ].each do |url|
      get url
      assert_nil cookies["pzlabs_client_id"], "expected no game cookie after #{url}"
    end
  end
end
