module PagesHelper
  # Tools and platforms, in the resume's words, grouped by the homepage's three focus areas: each focus card shows
  # its own four. The one list of tools the site keeps, so the homepage and About never carry two lists that drift
  # apart; :more holds the ones that belong to no single area (About shows the whole list, from Phase 3).
  TOOLS = {
    crm: [ "Salesforce", "HubSpot", "Outreach", "SQL" ],
    automation: [ "Zapier", "n8n", "Clay", "WhatsApp API" ],
    ai: [ "Claude API", "MCP", "Python", "Ruby on Rails" ],
    more: [ "JavaScript", "PostgreSQL" ]
  }.freeze

  # Each tool's small logo (app/assets/images/icons/tools/, made from About's icons). SQL is a language, with no logo
  # of its own: it shows a database.
  TOOL_ICONS = {
    "Salesforce" => "salesforce", "HubSpot" => "hubspot", "Outreach" => "outreach", "SQL" => "database",
    "Zapier" => "zapier", "n8n" => "n8n", "Clay" => "clay", "WhatsApp API" => "whatsapp",
    "Claude API" => "claude", "MCP" => "mcp", "Python" => "python", "Ruby on Rails" => "rails",
    "JavaScript" => "javascript", "PostgreSQL" => "postgresql"
  }.freeze

  # The homepage's focus areas, in the order the hero's statement names them
  FOCUS_AREAS = %i[crm automation ai].freeze

  # Thin line icons, drawn on a 24px grid in the loop icon's style: the process steps' icons
  LINE_ICONS = {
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
    icon = TOOL_ICONS[tool]
    tag.li(class: "stack-tag tool-tag") do
      safe_join([
        (tag.span(class: "tool-tag-icon", style: "--icon: url(#{asset_path("icons/tools/#{icon}.png")})") if icon),
        tool
      ].compact)
    end
  end

  # One of the LINE_ICONS, as an inline SVG (decorative)
  def line_icon(name, **options)
    shapes = LINE_ICONS.fetch(name).map { |element, attributes| tag.public_send(element, **attributes) }
    tag.svg(safe_join(shapes), viewBox: "0 0 24 24", width: 22, height: 22, aria: { hidden: true }, focusable: "false",
            **options)
  end

  # The contact address, kept in one place. Pages never carry it whole: email_link writes it reversed, in two
  # parts, and logic/contactLinks.js puts it together in the browser, out of reach of simple scrapers.
  CONTACT_EMAIL = { user: "avfcoelho", domain: "gmail.com" }.freeze

  # The WhatsApp number, kept in one place: international format, digits only (WhatsApp's wa.me format). Pages
  # carry it reversed (whatsapp_reversed), and logic/contactLinks.js puts the wa.me link together in the browser.
  CONTACT_WHATSAPP = "5511995873453".freeze

  # A link that becomes a mailto: link in the browser. With show_address, its text becomes the address too;
  # until then (and without JavaScript) it reads as the block's own content.
  def email_link(show_address: false, **options, &block)
    data = (options.delete(:data) || {}).merge(
      email_user: CONTACT_EMAIL[:user].reverse,
      email_domain: CONTACT_EMAIL[:domain].reverse,
      email_show: (show_address ? "true" : nil)
    ).compact
    link_to("#contact", options.merge(data: data), &block)
  end

  # A link that becomes the wa.me link in the browser (a new tab)
  def whatsapp_link(**options, &block)
    data = (options.delete(:data) || {}).merge(whatsapp: whatsapp_reversed)
    link_to("#contact", options.merge(data: data, target: "_blank", rel: "noopener"), &block)
  end

  # The number as pages carry it: for data-whatsapp attributes, and the %{whatsapp} in i18n links
  def whatsapp_reversed
    CONTACT_WHATSAPP.reverse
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
