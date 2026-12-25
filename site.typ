// Root Typst 0.15 bundle manifest for carruc.eu.
// Build with: typst compile --features bundle,html --format bundle site.typ _site

#import "lib/config.typ": (
  site, include-drafts, sort-entries, entry-section, entry-url, entry-pdf-url,
)
#import "lib/html-layout.typ": page-shell, entry-list, entry-page
#import "lib/pdf-layout.typ": pdf-document
#import "lib/feeds.typ": build-rss, build-sitemap
#import "content/home.typ": home-content

// --- Content registry ---
#import "content/papers/uwb-localisation.typ" as p-uwb
#import "content/papers/tortellmini/index.typ" as p-tortellmini

#import "content/articles/books-ive-read.typ" as a-books
#import "content/articles/contro-teoria-gene-egoista.typ" as a-gene
#import "content/articles/creactive-guide.typ" as a-creactive
#import "content/articles/sulla-ruminazione.typ" as a-ruminazione

#let all-papers = sort-entries((p-uwb, p-tortellmini))
#let all-articles = sort-entries((a-books, a-creactive, a-gene, a-ruminazione))

#let visible-papers = all-papers.filter(e => include-drafts or not e.meta.at("draft", default: false))
#let visible-articles = all-articles.filter(e => include-drafts or not e.meta.at("draft", default: false))
#let all-visible = visible-papers + visible-articles
#let all-published = (all-papers + all-articles).filter(e => not e.meta.at("draft", default: false))

// --- Static assets ---
#asset("CNAME", read("CNAME", encoding: none))
#asset(".nojekyll", bytes(""))
#asset("assets/favicon.svg", read("static/favicon.svg", encoding: none))
#asset("assets/style.css", read("static/style.css", encoding: none))
#asset("assets/theme.js", read("static/theme.js", encoding: none))

// Self-hosted fonts
#for f in (
  "charter_regular.woff2",
  "charter_italic.woff2",
  "charter_bold.woff2",
  "charter_bold_italic.woff2",
) {
  asset("assets/fonts/charter/" + f, read("static/fonts/charter/" + f, encoding: none))
}
#for f in (
  "FunnelSans-Regular.woff2",
  "FunnelSans-Italic.woff2",
  "FunnelSans-Medium.woff2",
  "FunnelSans-SemiBold.woff2",
  "FunnelSans-Bold.woff2",
) {
  asset("assets/fonts/funnel-sans/" + f, read("static/fonts/funnel-sans/" + f, encoding: none))
}

// Figures, images, and static PDFs
#asset("assets/figures/pietro-carrucciu.webp", read("static/figures/pietro-carrucciu.webp", encoding: none))
#for f in ("cross-validation.png", "room-setup.png", "spatial-coverage.png") {
  asset("assets/figures/uwb/" + f, read("static/figures/uwb/" + f, encoding: none))
}
#for f in ("books.png", "creactive.png", "dna.png") {
  asset("assets/images/" + f, read("static/images/" + f, encoding: none))
}
#if include-drafts {
  asset("assets/images/rumination.png", read("static/images/rumination.png", encoding: none))
}
#asset("assets/papers/uwb-report.pdf", read("static/papers/uwb-report.pdf", encoding: none))

// torteLLMini native report figures
#for f in (
  "data-funnel.png",
  "midtrain-mix.png",
  "tok-vocab-size-ablation.png",
  "tok-v1-vs-v2-vocab.png",
  "tok-fertility-comparison.png",
  "bs-scaling.png",
) {
  asset("assets/papers/tortellmini/figures/" + f, read("content/papers/tortellmini/figures/" + f, encoding: none))
}

// --- Generated feeds & sitemap (always exclude drafts) ---
#asset("feed.xml", bytes(build-rss(site, all-published)))
#let sitemap-paths = (
  "/",
  "/papers/",
  "/articles/",
) + all-published.map(e => entry-url(e.meta)) + all-published.filter(e => e.meta.at("auto-pdf", default: true)).map(e => entry-pdf-url(e.meta))
#asset("sitemap.xml", bytes(build-sitemap(site, sitemap-paths)))

// --- Top-level HTML pages ---
#document("index.html", title: [#site.name])[
  #page-shell(
    title: site.name,
    description: site.description,
    path: "/",
    active-nav: "home",
    home-content(visible-papers, visible-articles),
  )
]

#document("papers/index.html", title: [Papers])[
  #page-shell(
    title: "Papers",
    description: "Research papers, reports, and technical notes by Pietro Carrucciu.",
    path: "/papers/",
    active-nav: "papers",
    {
      html.elem("h1", [Papers])
      html.elem("p", attrs: (class: "page-intro muted"), [Research papers and technical reports. Each Typst source compiles to both web HTML and a downloadable PDF.])
      entry-list(visible-papers)
    },
  )
]

#document("articles/index.html", title: [Articles])[
  #page-shell(
    title: "Articles",
    description: "Essays, guides, and reading notes by Pietro Carrucciu.",
    path: "/articles/",
    active-nav: "articles",
    {
      html.elem("h1", [Articles])
      html.elem("p", attrs: (class: "page-intro muted"), [Essays, guides, and reading notes in English and Italian.])
      entry-list(visible-articles)
    },
  )
]

#document("404.html", title: [Page not found])[
  #page-shell(
    title: "Page not found",
    description: "The requested page could not be found.",
    path: "/404.html",
    noindex: true,
    {
      html.elem("h1", [404])
      html.elem("p", [Page not found.])
      html.elem("p", html.elem("a", attrs: (href: "/"), [← Back to home]))
    },
  )
]

// --- Per-entry HTML pages + paired auto-compiled PDFs ---
#for entry in all-visible {
  let m = entry.meta
  let section = entry-section(m)
  document(section + "/" + m.slug + "/index.html", title: [#m.title])[
    #entry-page(m, entry.body)
  ]
  if m.at("auto-pdf", default: true) and m.at("pdf-template", default: "default") != "native" {
    document(section + "/" + m.slug + ".pdf", title: [#m.title])[
      #pdf-document(m, entry.body)
    ]
  }
}
