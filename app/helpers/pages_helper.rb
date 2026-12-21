module PagesHelper
  # The site's one list of tools and platforms, in the resume's words, grouped as About's Technologies shows them
  # (group names in i18n: about.tools.*). The homepage and About never carry two lists that drift apart: the focus
  # cards' four each (FOCUS_TOOLS) come from this list.
  TOOLS = {
    gtm: [ "Salesforce", "HubSpot", "Outreach", "Clay", "SQL" ],
    automation: [ "Zapier", "n8n", "WhatsApp API", "APIs" ],
    ai: [ "Claude API", "MCP" ],
    engineering: [ "Ruby on Rails", "Python", "JavaScript", "Node.js", "HTML5", "CSS3", "PostgreSQL", "TDD", "i18n" ],
    infrastructure: [ "Docker", "CI/CD", "Hostinger", "Railway", "Cloudflare" ],
    games: [ "Unity", "C#", "Figma" ]
  }.freeze

  # The homepage's focus areas, in the order the hero's statement names them, and the four tools each card shows
  FOCUS_AREAS = %i[crm automation ai].freeze
  FOCUS_TOOLS = {
    crm: [ "Salesforce", "HubSpot", "Outreach", "SQL" ],
    automation: [ "Zapier", "n8n", "Clay", "WhatsApp API" ],
    ai: [ "Claude API", "MCP", "Python", "Ruby on Rails" ]
  }.freeze

  # Each tool's small logo (app/assets/images/icons/tools/, made from About's icons). SQL is a language, with no logo
  # of its own: it shows a database. i18n shows a globe.
  TOOL_ICONS = {
    "Salesforce" => "salesforce", "HubSpot" => "hubspot", "Outreach" => "outreach", "Clay" => "clay",
    "SQL" => "database", "Zapier" => "zapier", "n8n" => "n8n", "WhatsApp API" => "whatsapp", "APIs" => "api",
    "Claude API" => "claude", "MCP" => "mcp", "Ruby on Rails" => "rails", "Python" => "python",
    "JavaScript" => "javascript", "Node.js" => "nodejs", "HTML5" => "html", "CSS3" => "css",
    "PostgreSQL" => "postgresql", "TDD" => "tdd", "i18n" => "i18n", "Docker" => "docker", "CI/CD" => "cicd",
    "Hostinger" => "hostinger", "Railway" => "railway", "Cloudflare" => "cloudflare", "Unity" => "unity",
    "C#" => "csharp", "Figma" => "figma"
  }.freeze

  # Where each tool's card on About leads (a new tab): its own site, or, for what has none (a language, a practice),
  # its documentation or reference page. Checked 2026-12-17.
  TOOL_URLS = {
    "Salesforce" => "https://www.salesforce.com", "HubSpot" => "https://www.hubspot.com",
    "Outreach" => "https://www.outreach.ai", "Clay" => "https://www.clay.com", "SQL" => "https://en.wikipedia.org/wiki/SQL",
    "Zapier" => "https://zapier.com", "n8n" => "https://n8n.io",
    "WhatsApp API" => "https://business.whatsapp.com/products/business-platform", "APIs" => "https://en.wikipedia.org/wiki/API",
    "Claude API" => "https://claude.com/platform/api", "MCP" => "https://modelcontextprotocol.io",
    "Ruby on Rails" => "https://rubyonrails.org", "Python" => "https://www.python.org",
    "JavaScript" => "https://developer.mozilla.org/en-US/docs/Web/JavaScript", "Node.js" => "https://nodejs.org",
    "HTML5" => "https://developer.mozilla.org/en-US/docs/Web/HTML", "CSS3" => "https://developer.mozilla.org/en-US/docs/Web/CSS",
    "PostgreSQL" => "https://www.postgresql.org", "TDD" => "https://en.wikipedia.org/wiki/Test-driven_development",
    "i18n" => "https://guides.rubyonrails.org/i18n.html", "Docker" => "https://www.docker.com",
    "CI/CD" => "https://en.wikipedia.org/wiki/CI/CD", "Hostinger" => "https://www.hostinger.com",
    "Railway" => "https://railway.com", "Cloudflare" => "https://www.cloudflare.com", "Unity" => "https://unity.com",
    "C#" => "https://learn.microsoft.com/en-us/dotnet/csharp/", "Figma" => "https://www.figma.com"
  }.freeze

  # The Projects page's groups (decision 3), in order: each a list of the projects list's keys
  PROJECT_GROUPS = {
    revenue: %w[provenance_pipeline n8n_whatsapp],
    products: %w[jiko acoelho],
    games: %w[trofy games play]
  }.freeze

  # Thin line icons, drawn on a 24px grid in the loop icon's style: the process steps', About's Solutions cards (the
  # focus areas: a funnel, a bolt, sparkles) and About's bio lines (a briefcase, a map pin)
  LINE_ICONS = {
    crm: [ [ :path, { d: "M3 4.5h18l-7 8.5v5.5l-4 2V13z" } ] ],
    automation: [ [ :path, { d: "M13 2.5 4.5 13.5H11l-1 8 8.5-11H12z" } ] ],
    ai: [ [ :path, { d: "M10.5 3.5 12.2 8l4.5 1.7-4.5 1.7-1.7 4.6-1.7-4.6-4.5-1.7L8.8 8z" } ],
          [ :path, { d: "M18 13.5l.9 2.3 2.3.9-2.3.9-.9 2.3-.9-2.3-2.3-.9 2.3-.9z" } ] ],
    role: [ [ :rect, { x: 3, y: 7, width: 18, height: 13, rx: 2 } ], [ :path, { d: "M8.5 7V5a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2v2M3 13h18" } ] ],
    location: [ [ :path, { d: "M12 21s-7-6.1-7-11.2a7 7 0 0 1 14 0C19 14.9 12 21 12 21z" } ],
                [ :circle, { cx: 12, cy: 9.8, r: 2.6 } ] ],
    review: [ [ :circle, { cx: 10.5, cy: 10.5, r: 6.5 } ], [ :path, { d: "M15.3 15.3 20.5 20.5" } ] ],
    propose: [ [ :path, { d: "M15.5 2.5l3 3L8 16l-4 1 1-4z" } ], [ :path, { d: "M13.5 4.5l3 3" } ],
               [ :rect, { x: 3, y: 18, width: 18, height: 3.5, rx: 1 } ], [ :path, { d: "M8 18v1.6M12 18v1.6M16 18v1.6" } ] ],
    implement: [ [ :path, { d: "M8 7l-5 5 5 5M16 7l5 5-5 5M14 4l-4 16" } ] ],
    monitor: [ [ :path, { d: "M3 3v18h18" } ], [ :path, { d: "M7 15l4-4 3 3 6-7" } ] ],
    document: [ [ :path, { d: "M12 6.5C9.5 4.8 6 4.5 3 5.5v13c3-1 6.5-.7 9 1 2.5-1.7 6-2 9-1v-13c-3-1-6.5-.7-9 1z" } ],
                [ :path, { d: "M12 6.5v13" } ] ]
  }.freeze

  # A tool's tag: its logo (a mask, drawn in the tag's text colour), then its name
  def tool_tag(tool)
    tag.li(class: "stack-tag tool-tag") { safe_join([ tool_logo(tool, class: "tool-tag-icon"), tool ].compact) }
  end

  # A tool's logo, as a mask filled with the current text colour (nil for a tool without one)
  def tool_logo(tool, **options)
    icon = TOOL_ICONS[tool]
    return unless icon

    tag.span(**options, style: "--icon: url(#{asset_path("icons/tools/#{icon}.png")})", aria: { hidden: true })
  end

  # One of the LINE_ICONS, as an inline SVG (decorative)
  def line_icon(name, **options)
    shapes = LINE_ICONS.fetch(name).map { |element, attributes| tag.public_send(element, **attributes) }
    tag.svg(safe_join(shapes), viewBox: "0 0 24 24", width: 22, height: 22, aria: { hidden: true }, focusable: "false",
            **options)
  end

  # The contact address and WhatsApp number, kept out of the repo: in the encrypted credentials (contact: email,
  # whatsapp; bin/rails credentials:edit). They're read when a page first needs them, never at boot, since the Docker
  # build compiles assets without the key. Tests, and a clone without the key, use these stand-ins instead (a
  # made-up address and number); production without the real ones fails loudly rather than showing broken links.
  CONTACT_STAND_IN = { email: "someone@example.com", whatsapp: "15555550100" }.freeze

  # { email_user:, email_domain:, whatsapp: }, the number in international format, digits only (wa.me's format)
  def self.contact
    @contact ||= begin
      values = Rails.application.credentials.contact unless Rails.env.test?
      if values.blank?
        raise "The contact details are missing from the credentials (contact: email, whatsapp)" if Rails.env.production?
        values = CONTACT_STAND_IN
      end
      user, domain = values.fetch(:email).split("@", 2)
      { email_user: user, email_domain: domain, whatsapp: values.fetch(:whatsapp).to_s }.freeze
    end
  end

  # The address as pages carry it: reversed, in two parts (data-email-user, data-email-domain, and the
  # %{email_user} / %{email_domain} in i18n links). Pages never carry it whole; logic/contactLinks.js puts it
  # together in the browser, on click.
  def email_data
    { email_user: PagesHelper.contact[:email_user].reverse, email_domain: PagesHelper.contact[:email_domain].reverse }
  end

  # A link that becomes a mailto: link in the browser, only once someone clicks it (logic/contactLinks.js). With
  # reveal, the click that opens the mail app also shows the address in place of its label (a .js-email-text inside
  # it, or the whole link), for anyone without a mail app. Without JavaScript it reads as the block's own content.
  def email_link(reveal: false, **options, &block)
    data = (options.delete(:data) || {}).merge(email_data, email_reveal: (reveal ? "true" : nil)).compact
    link_to("#contact", options.merge(data: data), &block)
  end

  # A link that becomes the wa.me link in the browser, only once someone clicks it (a new tab)
  def whatsapp_link(**options, &block)
    data = (options.delete(:data) || {}).merge(whatsapp: whatsapp_reversed)
    link_to("#contact", options.merge(data: data, target: "_blank", rel: "noopener"), &block)
  end

  # The number as pages carry it: for data-whatsapp attributes, and the %{whatsapp} in i18n links
  def whatsapp_reversed
    PagesHelper.contact[:whatsapp].reverse
  end

  # Renders a post image, or a labelled placeholder box until the image file exists.
  def post_image_or_placeholder(path, alt:)
    if asset_exists?(path)
      image_tag path, alt: alt, class: "post-image drop-shadow js-zoomable-image"
    else
      tag.div(alt, class: "post-image-placeholder", role: "img", aria: { label: alt })
    end
  end

  # A GitHub button that names the file it opens, e.g. "docs/build-stages.md: Project stages as built".
  def github_doc_button(url, label:, path: nil)
    tag.button(class: "js-animated-button cta-button nav-button social doc-button post-self-center",
               data: { action: "navigate", target: url, new_tab: "true" }) do
      text = path ? safe_join([ tag.span("#{path}:", class: "doc-button-path"), " ", label ]) : label
      safe_join([
        image_tag("icons/icon_github_dark.png", class: "button-icon"),
        tag.span(text, class: "doc-button-text")
      ])
    end
  end
end
