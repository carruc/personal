// Site configuration, links, and shared formatting helpers.

#let site = (
  name: "Pietro Carrucciu",
  handle: "carruc",
  url: "https://carruc.eu",
  domain: "carruc.eu",
  description: "Personal website of Pietro Carrucciu. Papers and articles on machine learning for sensor data, language models, and systems.",
  primary-links: (
    (label: "GitHub", href: "https://github.com/carruc", icon: "github"),
    (label: "LinkedIn", href: "https://linkedin.com/in/pietro-carrucciu", icon: "linkedin"),
    (label: "Résumé", href: "https://drive.google.com/file/d/1Cyeki9amILsMXgBwQ_GLpQLQi-4kPVTC/view?usp=sharing", icon: "resume"),
  ),
  secondary-links: (
    (label: "Book a call", href: "https://cal.com/carruc/meet"),
    (label: "RSS", href: "/feed.xml"),
  ),
)

#let include-drafts = sys.inputs.at("drafts", default: "false") == "true"

#let entry-section(meta) = if meta.kind == "paper" { "papers" } else { "articles" }

#let entry-url(meta) = "/" + entry-section(meta) + "/" + meta.slug + "/"

#let entry-pdf-url(meta) = "/" + entry-section(meta) + "/" + meta.slug + ".pdf"

#let abs-url(path) = {
  if path.starts-with("http://") or path.starts-with("https://") {
    path
  } else {
    site.url + path
  }
}

#let iso-date(d) = d.display("[year]-[month]-[day]")

#let short-date(d) = d.display("[day padding:none] [month repr:short] [year]")

#let rfc2822-date(d) = d.display("[weekday repr:short], [day] [month repr:short] [year] 00:00:00 +0000")

#let date-sort-key(d) = d.display("[year][month][day]")

#let sort-entries(entries) = {
  entries.sorted(key: e => date-sort-key(e.meta.date)).rev()
}

#let lang-label(lang) = if lang == "it" { "IT" } else { "EN" }

#let lang-name(lang) = if lang == "it" { "Italian" } else { "English" }

#let xml-escape(s) = {
  str(s)
    .replace("&", "&amp;")
    .replace("<", "&lt;")
    .replace(">", "&gt;")
    .replace("\"", "&quot;")
    .replace("'", "&apos;")
}

#let content-to-text(c) = {
  if type(c) == str {
    c
  } else if type(c) == content {
    if c.has("text") {
      c.text
    } else if c.has("children") {
      c.children.map(content-to-text).join("")
    } else if c.has("body") {
      content-to-text(c.body)
    } else if c.func() == [ ].func() {
      " "
    } else if c.func() == smartquote {
      if c.double { "\"" } else { "’" }
    } else {
      ""
    }
  } else {
    ""
  }
}

#let slugify(s) = {
  let out = lower(s)
    .replace("à", "a").replace("á", "a").replace("â", "a").replace("ä", "a")
    .replace("è", "e").replace("é", "e").replace("ê", "e").replace("ë", "e")
    .replace("ì", "i").replace("í", "i").replace("î", "i").replace("ï", "i")
    .replace("ò", "o").replace("ó", "o").replace("ô", "o").replace("ö", "o")
    .replace("ù", "u").replace("ú", "u").replace("û", "u").replace("ü", "u")
    .replace("’", "").replace("'", "").replace("\"", "")
    .replace("?", "").replace("!", "").replace(".", "").replace(",", "")
    .replace(":", "").replace(";", "").replace("(", "").replace(")", "")
    .replace("/", "-").replace("_", "-")
  let parts = out.split(" ").filter(p => p != "")
  let joined = parts.join("-")
  joined.replace("--", "-")
}
