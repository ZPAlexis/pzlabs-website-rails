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
    # Its poster heads the page and is its link preview
    assert_select "img.post-banner-image[src*='JIKO_poster'][alt=?]", I18n.t("portfolio.jiko.alt.banner", locale: :en)
    assert_select ".post-cover-play-button", 0
    assert_select "meta[property='og:image']" do |tags|
      assert_match %r{/assets/projects/jiko/JIKO_poster-\w+\.png\z}, tags.first["content"]
    end
  end

  test "Trofy's header is its phone mockup, sized by the page, with its alt text in each language" do
    %i[en pt].each do |locale|
      get pages_trofy_url(locale: locale)
      assert_select ".post-banner-cover.trofy img.post-cover-mockup[src*='Trofy_mockup_banner'][alt=?]", I18n.t("portfolio.trofy.alt.banner", locale: locale)
      assert_select "meta[property='og:image']" do |tags|
        assert_match %r{/assets/projects/trofy/Trofy_preview-\w+\.jpg\z}, tags.first["content"]
      end
    end
    assert_select "img[src*='Cover_Trofy']", 0
  end

  test "the WhatsApp Feed Automation page opens on its laptop banner, also its link preview" do
    %i[en pt].each do |locale|
      get pages_n8n_whatsapp_url(locale: locale)
      assert_select "img.post-banner-image[src*='n8n_banner'][alt=?]", I18n.t("portfolio.n8n_whatsapp.alt.banner", locale: locale)
      assert_select "meta[property='og:image']" do |tags|
        assert_match %r{/assets/projects/n8n_whatsapp/n8n_banner-\w+\.png\z}, tags.first["content"]
      end
    end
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
    assert_select "a.post-code-link[data-email-user][data-email-domain]", 1
    assert_select "a.post-code-link[href^='https://www.linkedin.com/']", 1
    assert_select "a.post-code-link[data-whatsapp=?][target=_blank]", PagesHelper.contact[:whatsapp].reverse, text: "WhatsApp"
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

  test "the homepage's hero says hi, states what Alexis builds, what Alexis is looking for, and leads to About or contact" do
    get root_url(locale: :en)
    assert_response :success
    assert_select "h1", 1
    assert_select ".home-hero-bubble", "Hi! I'm Alexis"
    assert_select ".home-hero-title", I18n.t("home.hero.title", locale: :en)
    assert_select ".home-hero h1.home-hero-statement", text: /\AI build the systems that generate and manage revenue pipeline/
    assert_select ".home-hero-statement span", 3
    assert_select ".home-hero-statement span", "governed AI agents"
    assert_select ".home-hero-open", text: I18n.t("home.hero.open_to", locale: :en)
    assert_select ".home-flow[aria-hidden=true] .home-flow-dot", 6
    assert_select ".home-hero-actions a", 2
    assert_select ".home-hero-actions a.cta-button.primary[href=?]", "/en/about", text: "View my profile"
    assert_select ".home-hero-actions a[href=?]", "#contact", text: "Get in touch"
    assert_select ".cover-btn, .play-button, .js-coin-summary, .js-summary-menu-overlay, .game-analytics-section", 0
  end

  test "the app manifest names the site Alexis Coelho, with the face icon" do
    get pwa_manifest_url(format: :json)
    assert_response :success
    manifest = JSON.parse(response.body)
    assert_equal "Alexis Coelho", manifest["name"]
    assert_equal "Alexis Coelho", manifest["short_name"]
    assert_equal I18n.t("meta.description", locale: :en), manifest["description"]
    assert_equal [ "/icon.png?v=2" ], manifest["icons"].map { |icon| icon["src"] }.uniq
  end

  test "the favicons and the app icon carry one version, in the layout and the manifest, so browsers fetch them again when they change" do
    get root_url(locale: :en)
    links = css_select("link[rel=icon], link[rel=apple-touch-icon]").map { |link| link["href"] }
    assert_equal %w[/favicon.ico?v=2 /favicon.png?v=2 /icon.png?v=2], links
    get pwa_manifest_url(format: :json)
    versions = JSON.parse(response.body)["icons"].map { |icon| icon["src"][/v=(\d+)/, 1] }
    assert_equal links.map { |href| href[/v=(\d+)/, 1] }.uniq, versions.uniq
  end

  test "about's hero says what Alexis is looking for, under the photo and bio, once" do
    get about_url(locale: :en)
    looking_for = ActionController::Base.helpers.strip_tags(I18n.t("about.looking_for_html", locale: :en))
    assert_select ".about-hero-container > .about-hero-open", text: looking_for
    assert_select ".about-hero-open span span", "I want to join a revenue team for the long term and build the systems it runs on."
    assert_select ".about-hero-open .home-hero-status", 1
    assert_select ".about-hero-container > .about-hero-links > .cta-button", 4
    assert_select ".about-text-description", text: looking_for, count: 0
    assert_select ".about-bio-title-text", text: I18n.t("home.hero.open_to", locale: :en), count: 0
  end

  test "the homepage never writes the email address whole, and its button carries the envelope" do
    get root_url(locale: :en)
    address = PagesHelper.contact.values_at(:email_user, :email_domain).join("@")
    assert_not_includes response.body, address
    assert_not_includes response.body, "mailto:"
    assert_select "#contact a.home-contact-address[data-email-user=?][data-email-domain=?][data-email-reveal=true]",
      PagesHelper.contact[:email_user].reverse, PagesHelper.contact[:email_domain].reverse
    assert_select "#contact a.home-contact-address img.button-icon[alt='']", 1
    assert_select "#contact", text: /Resume on request/, count: 0
    assert_select "#contact a[data-whatsapp=?][target=_blank]", PagesHelper.contact[:whatsapp].reverse, text: "WhatsApp"
  end

  test "no page writes the email address whole, nor the old one" do
    address = PagesHelper.contact.values_at(:email_user, :email_domain).join("@")
    [ about_url(locale: :en), pages_provenance_pipeline_url(locale: :pt) ].each do |url|
      get url
      assert_not_includes response.body, address, url
      assert_not_includes response.body, "mailto:", url
      assert_no_match(/[\w.+-]+@pzlabs\.tech/, response.body, url)
    end
    get about_url(locale: :en)
    assert_select "a[data-email-user=?][data-email-domain=?]", PagesHelper.contact[:email_user].reverse,
      PagesHelper.contact[:email_domain].reverse, 2
    assert_select "a[data-email-user][aria-label=?]", "Email", 1
    assert_select "[data-action=navigate][data-target='#']", 0
  end

  test "the homepage's outside link (the live demo) uses the cards' SVG arrow, not the arrow character phones draw as an emoji" do
    get root_url(locale: :en)
    assert_not_includes response.body, "\u2197"
    assert_select ".home-proof-link[href=?][target=_blank] svg.home-proof-arrow-out path", "https://provenance.pzlabs.tech"
  end

  test "each game page leads to the other game first, and its project list skips the Game Prototypes card" do
    { pages_born_survivor_url(locale: :en) => "/en/projects/flappy_astronaut",
      pages_flappy_astronaut_url(locale: :pt) => "/pt/projects/born_survivor" }.each do |url, other|
      get url
      locale = url.include?("/pt/") ? :pt : :en
      assert_select "p.text-highlight", text: I18n.t("projects.other_game_prototype", locale: locale)
      assert_select "a.project-card-link[href=?]", other, 1
      assert_select "a.project-card-link[href=?]", "/#{locale}/projects/games", 0
      assert_select "a.project-card-link[href=?]", "/#{locale}/projects/provenance_pipeline", 1
    end
  end

  test "the hero bubble carries its extra lines, five in each language, none over 30 characters" do
    %i[en pt].each do |locale|
      lines = I18n.t("home.hero.bubble_lines", locale: locale)
      assert_equal 5, lines.size, locale
      lines.each { |line| assert_operator line.length, :<=, 30, "#{locale}: #{line}" }
      get root_url(locale: locale)
      assert_select ".js-hero-greeting[data-lines=?] .js-hero-bubble", lines.to_json, text: I18n.t("home.hero.bubble", locale: locale)
    end
  end

  test "tests use stand-ins for the contact details, never the credentials" do
    assert_equal({ email_user: "someone", email_domain: "example.com", whatsapp: "15555550100" }, PagesHelper.contact)
  end

  test "no page writes the WhatsApp number whole" do
    [ root_url(locale: :en), about_url(locale: :pt), pages_provenance_pipeline_url(locale: :en),
      pages_provenance_pipeline_url(locale: :pt) ].each do |url|
      get url
      assert_response :success
      assert_not_includes response.body, PagesHelper.contact[:whatsapp], url
      assert_not_includes response.body, "wa.me", url
    end
    get about_url(locale: :en)
    assert_select "a[data-whatsapp=?][target=_blank]", PagesHelper.contact[:whatsapp].reverse, 2
    assert_select "a[data-whatsapp][aria-label=?]", "WhatsApp", 1
  end

  test "the homepage shows the capabilities, the focus cards with their tools and proof, how I work and selected work" do
    get root_url(locale: :en)
    assert_select "h2.visually-hidden#focus-title", "What I can do for you"
    assert_select ".tag-marquee.js-tag-marquee[role=group][aria-label=?]", "Capabilities"
    assert_select ".tag-marquee-static li.stack-tag", 9
    assert_select ".tag-marquee-rows .tag-marquee-window", 2
    assert_select ".tag-marquee-rows .tag-marquee-list:not([aria-hidden]) li.stack-tag", 9
    assert_select ".tag-marquee-rows .tag-marquee-list[aria-hidden=true] li.stack-tag", 18
    assert_select ".tag-marquee li", text: /CRM Architecture|Workflow Automation/, count: 0

    assert_select ".home-focus-card", 3
    assert_select ".home-focus-card .home-focus-heading svg.home-focus-icon", 3
    assert_select ".home-focus-card:first-child .home-focus-title", "CRM, funnel design and dashboards"
    assert_select ".home-focus-card:last-child .home-focus-title", "AI processes and agents"
    assert_select ".home-focus-card .stack-tag", 12
    assert_select ".home-focus-card:first-child .stack-tag", text: "Salesforce"
    assert_select ".home-focus-card .tool-tag .tool-tag-icon[style*='icons/tools/']", 12
    assert_select ".home-focus-card .tool-tag", text: "SQL" do
      assert_select ".tool-tag-icon[style*='icons/tools/database']"
    end
    assert_select ".home-focus-card .stack-tag", text: "JavaScript", count: 0
    assert_select ".home-focus-card a.home-proof-link[href=?]", "/en/projects/n8n_whatsapp"
    assert_select ".home-focus-card a.home-proof-link[href=?]", "/en/about#background"
    assert_select ".home-focus-card a.home-proof-link[href=?]", "/en/projects/provenance_pipeline#solution"
    assert_select ".home-focus-card a.home-proof-link[href=?][target=_blank][rel=noopener]", "https://provenance.pzlabs.tech"

    assert_select "h2", text: "Implementation that sticks", count: 0
    assert_select "h2#process-title + p.home-text", I18n.t("home.process.intro", locale: :en)
    assert_select ".process-loop .process-step", 4
    assert_select ".process-loop .process-step svg.process-step-icon[aria-hidden=true]", 4
    assert_select ".process-band svg.process-step-icon", 1
    assert_select ".process-loop .process-step-title", text: "Review"
    assert_select ".process-band .process-step-title", "Document"
    # Built like the focus cards (the icon beside the title, then the text), with the step's number as the first row
    assert_select ".process-step > .process-step-number:first-child + .home-focus-heading.process-step-heading > svg.home-focus-icon + h3.home-focus-title", 4
    assert_select ".process-step > .process-step-heading + p.home-focus-text.process-step-text", 4
    assert_select ".process-band > .home-focus-heading > svg.home-focus-icon + h3.home-focus-title", 1

    assert_select ".home-section .project-container", 3
    assert_select ".home-section .project-container:nth-child(1) .project-title-text", "Provenance Pipeline"
    assert_select ".home-section .project-container:nth-child(2) a.project-card-link[href=?]", "/en/projects/n8n_whatsapp"
    assert_select ".home-section .project-container:nth-child(3) a.project-card-link[href=?]", "/en/projects/jiko"
    assert_select "a.home-all-link[href=?]", "/en/projects"
  end

  test "every tool in the list has its logo and its link, and the homepage's cards draw from the list" do
    assert_empty PagesHelper::FOCUS_TOOLS.values.flatten - PagesHelper::TOOLS.values.flatten
    PagesHelper::TOOLS.values.flatten.each do |tool|
      icon = PagesHelper::TOOL_ICONS[tool]
      assert icon, "#{tool} has no logo in PagesHelper::TOOL_ICONS"
      assert Rails.root.join("app/assets/images/icons/tools/#{icon}.png").exist?, "#{tool}'s logo file is missing"
      assert_match %r{\Ahttps://}, PagesHelper::TOOL_URLS[tool].to_s, "#{tool} has no link in PagesHelper::TOOL_URLS"
    end
  end

  test "the homepage renders in Portuguese, its links pointing at /pt pages" do
    get root_url(locale: :pt)
    assert_response :success
    assert_select ".home-hero-bubble", "Oi! Sou o Alexis"
    assert_select ".home-hero-statement span", "arquitetura de CRM"
    assert_select ".home-hero-open", text: I18n.t("home.hero.open_to", locale: :pt)
    assert_select ".home-hero-actions a.cta-button.primary[href=?]", "/pt/about", text: "Ver meu perfil"
    assert_select ".home-focus-card a.home-proof-link[href=?]", "/pt/about#background"
    assert_select ".home-focus-card a.home-proof-link[href=?]", "/pt/projects/provenance_pipeline#solution"
    assert_select ".home-section .project-container a.project-card-link[href^='/pt/projects/']", 3
    assert_select "a.home-all-link[href=?]", "/pt/projects"
    assert_select ".home-section-title#work-title", "Meus projetos"
  end

  test "the homepage has the same keys in English and Portuguese" do
    flatten = ->(hash, prefix = nil) do
      hash.flat_map do |key, value|
        path = [ prefix, key ].compact.join(".")
        value.is_a?(Hash) ? flatten.call(value, path) : [ path ]
      end
    end
    assert_equal flatten.call(I18n.t("home", locale: :en)).sort, flatten.call(I18n.t("home", locale: :pt)).sort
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

  test "about's coin game link opens the game on /play" do
    get about_url(locale: :en)
    assert_select "a.about-play-link[href=?]", "/en/play", text: /Try the coin game/
  end

  test "about's Solutions and Technologies follow the homepage and the one list of tools" do
    get about_url(locale: :en)
    assert_response :success
    assert_select ".about-bio-title-icon svg.about-line-icon", 2
    assert_select "img[src*='_gold']", 0

    assert_select "#services ~ .about-skills-container .about-skills-card.emphasis", 3
    assert_select ".about-skills-card.emphasis .about-skills-card-title", text: "CRM, funnel design and dashboards"
    assert_select ".about-skills-card.emphasis svg.about-line-icon", 3

    assert_select ".about-capabilities .stack-tag", I18n.t("home.capabilities.tags", locale: :en).size
    assert_select ".about-skills-card.small-card", PagesHelper::TOOLS.values.flatten.size
    assert_select ".about-skills-card.small-card .about-tool-logo[style*='icons/tools/']", PagesHelper::TOOLS.values.flatten.size
    assert_select ".about-skills-card.small-card.about-link-card[href^='https://'][target=_blank][rel=noopener]",
      PagesHelper::TOOLS.values.flatten.size
    assert_select "a.about-link-card[href=?]", "https://modelcontextprotocol.io", text: "MCP"
    assert_select "a.about-quote.about-link-card[href=?][target=_blank][rel=noopener]", "https://www.youtube.com/watch?v=_L4qauTiCY4"
    assert_select ".about-skills-tier-title", text: "Infrastructure"
    assert_select ".about-skills-card-title.skills", text: "Hostinger"
  end

  test "acoelho.dev follows outline B: the GTM restructure, three decisions and the coin game" do
    get pages_acoelho_url(locale: :en)
    assert_response :success
    ids = %w[architecture concepts evolution restructure stack coin-game deployment design timeline learnings]
    assert_equal ids.map { |id| "##{id}" }, css_select(".post-contents-link").map { |a| a["href"] }
    ids.each { |id| assert_select "h2.post-heading##{id}" }
    assert_select "#restructure ~ ul.post-bullet-list li", minimum: 6
    assert_select "#stack + p + ol li", 3
    assert_select "#coin-game ~ ul.post-text > li", 5
    assert_select "a.post-code-link[href=?]", "/en/play", minimum: 1
    assert_select "a.post-code-link[href$='app/javascript/play.js']", 1
    assert_select "a[href*='index.js'], a[href*='#L']", 0
    assert_select "img[src*='Flow_'], img[src*='Navbar_']", 0
    assert_select "ol.post-text-large-marker > li", 6
    # The overview: P1, the box, then how the site came to be (with /play)
    assert_select ".post-overview + p.post-text a.post-code-link[href=?]", "/en/play"
    assert_select ".analytics-container + a.post-play-link[href=?]", "/en/play", text: /Try the coin game/
    assert_select "ol.post-text-large-marker > li:last-child a[href=?]", "/en/about#ai", text: "How I use AI"
    # The concepts' lead-in comes before their image; Evolution ends on its list, straight into the restructure
    # (the one text link to it left is Concepts' closing line)
    assert_select "#concepts + p.post-text + img.post-image"
    assert_select "p.post-text a[href='#restructure']", 1

    get pages_acoelho_url(locale: :pt)
    assert_select "a.post-code-link[href=?]", "/pt/play", minimum: 1
    assert_select "ol.post-text-large-marker > li:last-child a[href=?]", "/pt/about#ai", text: "Como uso IA"
    assert_select "a.post-code-link[href=?]", "/en/play", 0
  end

  test "acoelho.dev and About have the same keys in English and Portuguese, and no text is missing" do
    flatten = ->(hash, prefix = nil) do
      hash.flat_map do |key, value|
        path = [ prefix, key ].compact.join(".")
        value.is_a?(Hash) ? flatten.call(value, path) : [ path ]
      end
    end
    %w[portfolio.acoelho about].each do |scope|
      assert_equal flatten.call(I18n.t(scope, locale: :en)).sort, flatten.call(I18n.t(scope, locale: :pt)).sort, scope
    end
    [ pages_acoelho_url(locale: :en), pages_acoelho_url(locale: :pt), about_url(locale: :en), about_url(locale: :pt),
      projects_url(locale: :pt) ].each do |url|
      get url
      assert_not_includes response.body, "translation missing", url
      assert_not_includes response.body, "translation_missing", url
    end
  end

  test "about's background runs six paragraphs into the quote, and the AI section ends on Provenance Pipeline" do
    get about_url(locale: :pt)
    assert_response :success
    assert_select "#background ~ p.about-text-description", 6
    assert_select "#background ~ p.about-text-description + a.about-quote", 1
    assert_select "#services", I18n.t("about.services_title", locale: :pt)
    assert_select "#services + p", 0
    assert_select ".about-text-title", text: I18n.t("about.intro_title", locale: :pt)
    assert_select "a.about-contact-cta.cta-button.primary[href=?]", "/pt#contact", text: "Entre em contato"
    assert_select "#skills", I18n.t("about.skills_title", locale: :pt)
    assert_select "#ai", I18n.t("about.ai_title", locale: :pt)
    assert_select "#ai ~ p.about-text-description:last-of-type a[href=?]", "/pt/projects/provenance_pipeline"
    assert_select "#background ~ p a[href=?]", "/pt/projects/jiko", 2
    assert_select "#background ~ p a[href=?]", "/pt/projects/trofy", 1
    assert_select "#interests ~ p.about-text-description", 3
    assert_includes response.body, "Fusion 360"
  end

  test "the Projects and acoelho.dev descriptions drop the gamified framing" do
    get projects_url(locale: :en)
    assert_select "meta[name=description][content=?]", "The projects I've built, from revenue systems and automation to products and games."
    assert_select ".about-projects-description", "The projects I've built, from revenue systems and automation to products and games."
    assert_select "a.project-card-link[href=?]", "/en/projects/acoelho"
    assert_select ".project-description-text", text: /structured to showcase my GTM work/

    get pages_acoelho_url(locale: :en)
    assert_select "meta[name=description][content=?]", "A hand-built portfolio, run like a production product, and structured to showcase my GTM work."
  end

  test "projects come in three groups, the coin game last" do
    get projects_url(locale: :en)
    assert_response :success
    assert_select ".projects-group-title", 3
    assert_select "#projects-revenue", "Revenue systems and automation"
    assert_select "section[aria-labelledby=projects-revenue] .project-container", 2
    assert_select "section[aria-labelledby=projects-products] a.project-card-link[href=?]", "/en/projects/acoelho"
    assert_select "section[aria-labelledby=projects-games] .project-container", 3
    assert_select "section[aria-labelledby=projects-games] .project-container:last-child a.project-card-link[href=?]",
      "/en/play", text: "Coin game"

    get pages_trofy_url(locale: :en)
    assert_select "a.project-card-link[href=?]", "/en/play", count: 0
  end

  test "pages set no game cookie: only playing does" do
    [ root_url(locale: :en), play_url(locale: :en), pages_acoelho_url(locale: :en) ].each do |url|
      get url
      assert_nil cookies["pzlabs_client_id"], "expected no game cookie after #{url}"
    end
  end
end
