// Academic A4 PDF template rendered from the same .typ source files.

#import "config.typ": site, entry-url, abs-url, short-date

#let pdf-document(meta, body) = {
  let lang = meta.at("lang", default: "en")
  let typ-lang = if lang == "it" { "it" } else { "en" }
  let authors = meta.at("authors", default: (site.name,))
  let canonical = abs-url(entry-url(meta))

  set document(title: meta.title, author: authors)
  set page(
    paper: "a4",
    margin: (x: 2.5cm, y: 2.4cm),
    header: context {
      if counter(page).get().first() > 1 {
        set text(size: 8.5pt, fill: luma(100))
        grid(
          columns: (1fr, auto),
          meta.title,
          short-date(meta.date),
        )
        v(-6pt)
        line(length: 100%, stroke: 0.4pt + luma(200))
      }
    },
    footer: context {
      set text(size: 8.5pt, fill: luma(100))
      line(length: 100%, stroke: 0.4pt + luma(200))
      v(-6pt)
      grid(
        columns: (1fr, auto),
        link(canonical)[#canonical],
        counter(page).display("1 / 1", both: true),
      )
    },
  )

  set text(font: "Libertinus Serif", size: 10.5pt, lang: typ-lang, fill: rgb("#1b1a18"))
  set par(justify: true, leading: 0.68em, spacing: 0.9em)
  show raw: set text(font: "DejaVu Sans Mono", size: 8.8pt)
  show link: set text(fill: rgb("#733b6e"))
  show heading: set text(weight: "bold")
  show heading.where(level: 1): it => block(above: 1.5em, below: 0.6em, text(size: 13.5pt, it))
  show heading.where(level: 2): it => block(above: 1.3em, below: 0.5em, text(size: 12pt, it))
  show heading.where(level: 3): it => block(above: 1.1em, below: 0.4em, text(size: 10.8pt, it))
  set table(stroke: 0.4pt + luma(180), inset: 6pt)
  show table.cell.where(y: 0): set text(weight: "bold")
  show figure.caption: set text(size: 9pt, fill: luma(75))

  // Reset counters per PDF document so bundle compilation stays isolated.
  counter(heading).update(0)
  counter(footnote).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)

  // Title block
  block(below: 1.4em, {
    if meta.at("draft", default: false) {
      block(
        fill: rgb("#fff3cd"),
        inset: (x: 8pt, y: 4pt),
        radius: 2pt,
        below: 0.8em,
        text(size: 8.5pt, weight: "bold", fill: rgb("#664d03"))[DRAFT — NOT FOR DISTRIBUTION],
      )
    }
    text(size: 20pt, weight: "bold", meta.title)
    v(0.45em)
    text(size: 10.5pt, authors.join(", "))
    h(1em)
    text(size: 9.5pt, fill: luma(90))[· #short-date(meta.date)]
    if meta.at("venue", default: none) != none {
      linebreak()
      text(size: 9.5pt, style: "italic", fill: luma(90), meta.venue)
    }
    v(0.8em)
    block(
      width: 100%,
      inset: (left: 10pt, y: 6pt),
      stroke: (left: 1.5pt + rgb("#733b6e")),
      text(size: 9.8pt, fill: luma(50), meta.summary),
    )
    let extra-links = meta.at("links", default: (:))
    if extra-links.len() > 0 {
      v(0.4em)
      set text(size: 9pt)
      extra-links.pairs().map(((k, v)) => {
        let label = if k == "report" { "Full report" } else if k == "dataset" { "Dataset" } else if k == "code" { "Code" } else if k == "arxiv" { "arXiv" } else { k }
        let href = if v.starts-with("/") { site.url + v } else { v }
        [#strong[#label:] #link(href)[#href]]
      }).join([ · ])
    }
    v(0.6em)
    line(length: 100%, stroke: 0.6pt + luma(190))
  })

  body
}
