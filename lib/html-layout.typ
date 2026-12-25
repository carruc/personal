// Shared HTML shell, navigation, TOC, footnotes, dynamic palettes, and listing components.

#import "config.typ": (
  site, entry-section, entry-url, entry-pdf-url, abs-url,
  iso-date, short-date, lang-label, lang-name,
)
#import "palettes.typ": palette-css

#let _svg-icon(name) = {
  if name == "github" {
    html.elem("svg", attrs: (viewBox: "0 0 24 24", width: "16", height: "16", fill: "currentColor", "aria-hidden": "true"),
      html.elem("path", attrs: (d: "M12 .5C5.65.5.5 5.65.5 12c0 5.08 3.29 9.39 7.86 10.91.58.11.79-.25.79-.56 0-.27-.01-1.18-.02-2.14-3.2.7-3.87-1.36-3.87-1.36-.52-1.33-1.28-1.69-1.28-1.69-1.04-.71.08-.7.08-.7 1.15.08 1.76 1.18 1.76 1.18 1.02 1.76 2.69 1.25 3.34.96.1-.74.4-1.25.73-1.54-2.55-.29-5.24-1.28-5.24-5.68 0-1.26.45-2.28 1.18-3.09-.12-.29-.51-1.46.11-3.04 0 0 .97-.31 3.17 1.18a11 11 0 0 1 5.77 0c2.2-1.49 3.16-1.18 3.16-1.18.63 1.58.24 2.75.12 3.04.74.81 1.18 1.83 1.18 3.09 0 4.41-2.69 5.38-5.25 5.67.41.36.78 1.06.78 2.13 0 1.54-.01 2.78-.01 3.16 0 .31.21.67.8.56A11.51 11.51 0 0 0 23.5 12C23.5 5.65 18.35.5 12 .5Z"))
    )
  } else if name == "linkedin" {
    html.elem("svg", attrs: (viewBox: "0 0 24 24", width: "16", height: "16", fill: "currentColor", "aria-hidden": "true"),
      html.elem("path", attrs: (d: "M19 3A2 2 0 0 1 21 5v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h14m-.5 15.5v-5.3a3.26 3.26 0 0 0-3.26-3.26c-.85 0-1.84.52-2.28 1.3v-1.11h-2.79v8.37h2.79v-4.93c0-.77.62-1.4 1.39-1.4a1.4 1.4 0 0 1 1.4 1.4v4.93h2.75M6.88 8.56a1.68 1.68 0 0 0 1.68-1.68c0-.93-.75-1.69-1.68-1.69a1.69 1.69 0 0 0-1.69 1.69c0 .93.76 1.68 1.69 1.68m1.39 9.94v-8.37H5.5v8.37h2.77Z"))
    )
  } else if name == "resume" {
    html.elem("svg", attrs: (viewBox: "0 0 24 24", width: "16", height: "16", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true"), {
      html.elem("path", attrs: (d: "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z"))
      html.elem("path", attrs: (d: "M14 2v6h6M8 13h8M8 17h6"))
    })
  } else if name == "moon" {
    html.elem("svg", attrs: (class: "icon-moon", viewBox: "0 0 24 24", width: "16", height: "16", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true"),
      html.elem("path", attrs: (d: "M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79Z"))
    )
  } else if name == "sun" {
    html.elem("svg", attrs: (class: "icon-sun", viewBox: "0 0 24 24", width: "16", height: "16", fill: "none", stroke: "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true"), {
      html.elem("circle", attrs: (cx: "12", cy: "12", r: "4"))
      html.elem("path", attrs: (d: "M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"))
    })
  }
}

#let primary-links-bar() = {
  html.elem("ul", attrs: (class: "primary-links", "aria-label": "Profile links"), {
    for item in site.primary-links {
      html.elem("li",
        html.elem("a", attrs: (href: item.href, class: "link-pill"), {
          _svg-icon(item.icon)
          html.elem("span", item.label)
        })
      )
    }
  })
}

#let page-shell(
  title: site.name,
  description: site.description,
  path: "/",
  lang: "en-GB",
  og-type: "website",
  image: none,
  palette: none,
  noindex: false,
  active-nav: none,
  draft: false,
  body,
) = {
  let full-title = if title == site.name { site.name } else { title + " — " + site.name }
  let canonical = abs-url(path)
  let theme-override = palette-css(palette)

  html.elem("html", attrs: (lang: lang), {
    html.elem("head", {
      html.elem("meta", attrs: (charset: "utf-8"))
      html.elem("meta", attrs: (name: "viewport", content: "width=device-width, initial-scale=1"))
      html.elem("title", full-title)
      html.elem("meta", attrs: (name: "description", content: description))
      html.elem("link", attrs: (rel: "canonical", href: canonical))
      if noindex or draft {
        html.elem("meta", attrs: (name: "robots", content: "noindex"))
      }
      html.elem("meta", attrs: (property: "og:type", content: og-type))
      html.elem("meta", attrs: (property: "og:title", content: title))
      html.elem("meta", attrs: (property: "og:description", content: description))
      html.elem("meta", attrs: (property: "og:url", content: canonical))
      if image != none {
        html.elem("meta", attrs: (property: "og:image", content: abs-url(image)))
        html.elem("meta", attrs: (name: "twitter:card", content: "summary_large_image"))
        html.elem("meta", attrs: (name: "twitter:image", content: abs-url(image)))
      } else {
        html.elem("meta", attrs: (name: "twitter:card", content: "summary"))
      }
      html.elem("meta", attrs: (name: "twitter:title", content: title))
      html.elem("meta", attrs: (name: "twitter:description", content: description))
      html.elem("link", attrs: (rel: "icon", type: "image/svg+xml", href: "/assets/favicon.svg"))
      html.elem("link", attrs: (rel: "alternate", type: "application/rss+xml", title: site.name + " — Articles & Papers", href: "/feed.xml"))
      html.elem("link", attrs: (rel: "stylesheet", href: "/assets/style.css"))
      if theme-override != none {
        html.elem("style", theme-override)
      }
      html.elem("script", attrs: (src: "/assets/theme.js", defer: "defer"))[]
    })
    html.elem("body", {
      html.elem("a", attrs: (class: "skip-link", href: "#main"), [Skip to content])
      html.elem("header", attrs: (class: "site-header shell"), {
        html.elem("a", attrs: (class: "site-name", href: "/"), site.name)
        html.elem("nav", attrs: ("aria-label": "Main navigation"), {
          html.elem("a", attrs: (
            href: "/",
            ..if active-nav == "home" { ("aria-current": "page") } else { (:) },
          ), [Home])
          html.elem("a", attrs: (
            href: "/papers/",
            ..if active-nav == "papers" { ("aria-current": "page") } else { (:) },
          ), [Papers])
          html.elem("a", attrs: (
            href: "/articles/",
            ..if active-nav == "articles" { ("aria-current": "page") } else { (:) },
          ), [Articles])
          html.elem("button", attrs: (
            type: "button",
            class: "theme-toggle",
            "aria-label": "Toggle color theme",
            "aria-pressed": "false",
          ), {
            _svg-icon("moon")
            _svg-icon("sun")
          })
        })
      })
      html.elem("main", attrs: (id: "main", class: "shell", tabindex: "-1"), {
        if draft {
          html.elem("p", attrs: (class: "draft-notice"), [Draft · local preview only])
        }
        body
      })
      html.elem("footer", attrs: (class: "site-footer shell"), {
        html.elem("span", attrs: (class: "muted"), [Built with Typst · © #site.name])
        html.elem("ul", attrs: (class: "footer-links"), {
          for item in site.secondary-links {
            html.elem("li", html.elem("a", attrs: (href: item.href), item.label))
          }
        })
      })
    })
  })
}

#let lang-badge(lang) = {
  html.elem("span", attrs: (class: "lang-badge", title: lang-name(lang)), lang-label(lang))
}

#let entry-list(entries) = {
  if entries.len() == 0 {
    html.elem("p", attrs: (class: "muted"), [Nothing published yet.])
  } else {
    html.elem("ul", attrs: (class: "entry-list"), {
      for entry in entries {
        let m = entry.meta
        let url = entry-url(m)
        let auto-pdf = m.at("auto-pdf", default: true)
        let extra-links = m.at("links", default: (:))
        let lang = m.at("lang", default: "en-GB")
        html.elem("li", attrs: (class: "entry-row"), {
          html.elem("time", attrs: (class: "entry-date", datetime: iso-date(m.date)), short-date(m.date))
          html.elem("div", attrs: (class: "entry-main"), {
            html.elem("div", attrs: (class: "entry-title-line"), {
              html.elem("a", attrs: (class: "entry-title", href: url), m.title)
              lang-badge(lang)
              if m.at("draft", default: false) {
                html.elem("span", attrs: (class: "draft-badge"), [Draft])
              }
            })
            html.elem("p", attrs: (class: "entry-summary"), m.summary)
            if auto-pdf or extra-links.len() > 0 {
              html.elem("ul", attrs: (class: "entry-pills"), {
                if auto-pdf {
                  html.elem("li", html.elem("a", attrs: (href: entry-pdf-url(m)), [PDF]))
                }
                for (k, v) in extra-links {
                  let label = if k == "report" { "Full report" } else if k == "dataset" { "Dataset" } else if k == "code" { "Code" } else if k == "arxiv" { "arXiv" } else { k }
                  html.elem("li", html.elem("a", attrs: (href: v), label))
                }
              })
            }
          })
        })
      }
    })
  }
}

#let entry-page(meta, body) = {
  let section = entry-section(meta)
  let path = entry-url(meta)
  let lang = meta.at("lang", default: "en-GB")
  let auto-pdf = meta.at("auto-pdf", default: true)
  let extra-links = meta.at("links", default: (:))
  let show-toc = meta.at("toc", default: true)
  let heading-offset = meta.at("heading-offset", default: 0)
  let asset-base = meta.at("asset-base", default: none)
  let doc-key = section + "-" + meta.slug
  let fn-state = state("fn-" + doc-key, ())
  let toc-state = state("toc-" + doc-key, ())

  page-shell(
    title: meta.title,
    description: meta.summary,
    path: path,
    lang: lang,
    og-type: "article",
    image: meta.at("image", default: none),
    palette: meta.at("palette", default: none),
    active-nav: section,
    draft: meta.at("draft", default: false),
    {
      // Isolate counters per HTML document inside the multi-document bundle.
      counter(heading).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)

      // Native Typst document integration rules.
      show pagebreak: none
      show table: it => html.elem("div", attrs: (class: "table-wrap"), it)
      show image: it => {
        if asset-base != none {
          let s = str(it.source)
          let src = if s.starts-with("/") or s.starts-with("http://") or s.starts-with("https://") {
            s
          } else {
            asset-base + s
          }
          html.elem("img", attrs: (
            src: src,
            alt: if it.alt != none { it.alt } else { "" },
            loading: "lazy",
          ))
        } else {
          it
        }
      }

      show footnote: it => {
        fn-state.update(arr => arr + (it.body,))
        context {
          let n = str(fn-state.get().len())
          html.elem("sup", attrs: (id: "fnref-" + n, class: "fn-ref"),
            html.elem("a", attrs: (href: "#fn-" + n), n)
          )
        }
      }

      show heading: it => context {
        let eff = it.level + heading-offset
        let loc = here()
        let num-str = if it.numbering != none {
          counter(heading).display(it.numbering)
        } else {
          none
        }
        if eff >= 2 and eff <= 3 {
          toc-state.update(arr => arr + ((level: eff, loc: loc, body: it.body, num: num-str),))
        }
        let tag = "h" + str(calc.min(eff, 6))
        html.elem(tag, {
          if num-str != none {
            html.elem("span", attrs: (class: "heading-num"), num-str)
            [ ]
          }
          it.body
        })
      }

      html.elem("article", attrs: (class: "entry-article"), {
        html.elem("header", attrs: (class: "article-header"), {
          if meta.at("venue", default: none) != none {
            html.elem("p", attrs: (class: "article-kicker"), meta.venue)
          }
          html.elem("p", attrs: (class: "article-meta"), {
            html.elem("a", attrs: (href: "/" + section + "/"), if section == "papers" { "Papers" } else { "Articles" })
            [ · ]
            html.elem("time", attrs: (datetime: iso-date(meta.date)), short-date(meta.date))
            [ · ]
            lang-badge(lang)
          })
          html.elem("h1", meta.title)
          if meta.at("subtitle", default: none) != none {
            html.elem("p", attrs: (class: "article-subtitle"), meta.subtitle)
          }
          if meta.at("authors", default: ()).len() > 0 {
            html.elem("p", attrs: (class: "article-authors"), meta.authors.join(", "))
          }
          if meta.at("fields", default: ()).len() > 0 {
            html.elem("dl", attrs: (class: "article-fields"), {
              for (k, v) in meta.fields {
                html.elem("dt", k)
                html.elem("dd", v)
              }
            })
          }
          html.elem("p", attrs: (class: "article-summary"), meta.summary)
          if auto-pdf or extra-links.len() > 0 {
            html.elem("ul", attrs: (class: "entry-pills article-actions"), {
              if auto-pdf {
                html.elem("li", html.elem("a", attrs: (href: entry-pdf-url(meta), class: "pill-primary"), [Download PDF]))
              }
              for (k, v) in extra-links {
                let label = if k == "report" { "Full report (PDF)" } else if k == "dataset" { "Dataset" } else if k == "code" { "Code" } else if k == "arxiv" { "arXiv" } else { k }
                html.elem("li", html.elem("a", attrs: (href: v), label))
              }
            })
          }
        })

        if show-toc {
          context {
            let items = toc-state.final()
            if items.len() > 0 {
              html.elem("details", attrs: (class: "article-toc", open: "open"), {
                html.elem("summary", [Contents])
                html.elem("ul", {
                  for item in items {
                    let cls = if item.level >= 3 { "toc-sub" } else { "" }
                    html.elem("li", attrs: if cls != "" { (class: cls) } else { (:) },
                      link(item.loc, {
                        if item.num != none {
                          html.elem("span", attrs: (class: "heading-num"), item.num)
                          [ ]
                        }
                        item.body
                      })
                    )
                  }
                })
              })
            }
          }
        }

        html.elem("div", attrs: (class: "prose"), body)

        context {
          let notes = fn-state.final()
          if notes.len() > 0 {
            html.elem("section", attrs: (class: "footnotes", "aria-label": "Notes"), {
              html.elem("h2", [Notes])
              html.elem("ol", {
                for (i, nbody) in notes.enumerate() {
                  let n = str(i + 1)
                  html.elem("li", attrs: (id: "fn-" + n), {
                    nbody
                    [ ]
                    html.elem("a", attrs: (href: "#fnref-" + n, class: "fn-back", "aria-label": "Back to text"), [↩])
                  })
                }
              })
            })
          }
        }
      })
    },
  )
}
