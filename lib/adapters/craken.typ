// Target-aware adapter for documents written with @preview/craken-report:0.1.0.
// Uses Typst's embedded fonts (Libertinus Serif, New Computer Modern Math, DejaVu Sans Mono)
// for deterministic offline/CI PDF builds, and emits clean semantic HTML when targeting HTML.

#let palettes = (
  paper: (
    paper: rgb("#fbf7f0"),
    paper-warm: rgb("#f4eadc"),
    rule: rgb("#e3d5c1"),
    ink: rgb("#2e221b"),
    ink-soft: rgb("#6c5849"),
    rust: rgb("#a63f29"),
    amber: rgb("#8f5e0e"),
    moss: rgb("#55602e"),
    coral: rgb("#e9664e"),
    peach: rgb("#f8c597"),
  ),
  lantern: (
    paper: rgb("#1c1612"),
    paper-warm: rgb("#282019"),
    rule: rgb("#3b3029"),
    ink: rgb("#f0e6d8"),
    ink-soft: rgb("#b9a695"),
    rust: rgb("#f08b6e"),
    amber: rgb("#deac55"),
    moss: rgb("#adba7a"),
    coral: rgb("#e8735b"),
    peach: rgb("#6e4632"),
  ),
)

#let theme = sys.inputs.at("theme", default: "paper")
#let palette = palettes.at(theme)

#let series-colors = (palette.coral, palette.moss, palette.amber, palette.ink-soft)

// Built-in Typst fonts guarantee zero missing-font warnings locally and in CI.
#let fonts = (
  display: ("Libertinus Serif",),
  label: ("Libertinus Serif",),
  text: ("Libertinus Serif",),
  mono: ("DejaVu Sans Mono",),
  math: ("New Computer Modern Math",),
)

#let type-size = (
  title: 40pt,
  section: 17.5pt,
  subsection: 12.25pt,
  subsubsection: 10.5pt,
  label: 8.75pt,
  lede: 13pt,
  body: 10.5pt,
  caption: 8.75pt,
  note: 8.25pt,
  code: 8.75pt,
  tick: 8pt,
)

#let line-height = (
  title: 44pt,
  section: 22pt,
  body: 17.5pt,
  lede: 20pt,
  caption: 13.5pt,
  note: 12.25pt,
  code: 14pt,
)

#let spacing = (s1: 2.5pt, s2: 4.5pt, s4: 8.75pt, s6: 14pt, s8: 17.5pt, s12: 26.25pt, s24: 52.5pt)
#let radii = (s: 2pt, m: 5pt)

#let page-grid = (
  width: 210mm,
  height: 297mm,
  side: 22mm,
  top: 24mm,
  bottom: 26mm,
)

#let _lead(size, height) = height - size

#let _as-content(x) = if type(x) == content { x } else { [#x] }

#let label-text(fill: palette.ink-soft, body) = text(
  font: fonts.label,
  weight: 600,
  size: type-size.label,
  fill: fill,
  body,
)

#let lede(body) = context {
  if target() == "html" {
    show title: it => html.elem("h2", attrs: (class: "lede-title"), it.body)
    html.elem("section", attrs: (class: "lede"), body)
  } else {
    show title: it => block(below: 0.6em, text(
      font: fonts.display,
      size: type-size.section,
      weight: 600,
      fill: palette.ink,
      it.body,
    ))
    block(below: spacing.s12, {
      set text(size: type-size.lede)
      set par(leading: _lead(type-size.lede, line-height.lede), justify: false)
      body
    })
  }
}

#let comment(body, target: none, position: top, gap: 0.25em) = context {
  if std.target() == "html" {
    if target == none {
      html.elem("span", attrs: (class: "cell-note"), body)
    } else {
      html.elem("span", attrs: (class: "cell-stacked"), {
        if position == bottom {
          html.elem("span", attrs: (class: "cell-val"), target)
          html.elem("span", attrs: (class: "cell-note"), body)
        } else {
          html.elem("span", attrs: (class: "cell-note"), body)
          html.elem("span", attrs: (class: "cell-val"), target)
        }
      })
    }
  } else {
    let styled = align(right, text(
      size: type-size.caption,
      fill: palette.ink-soft,
      body,
    ))
    if target == none {
      styled
    } else {
      let items = if position == bottom {
        (target, styled)
      } else {
        (styled, target)
      }
      block(width: 100%, breakable: false, {
        stack(
          dir: ttb,
          spacing: gap,
          ..items,
        )
      })
    }
  }
}

#let _corner-mask(corner, r, bg, dx, dy) = {
  let sx = if corner.x == left { -1 } else { 1 }
  let sy = if corner.y == top { -1 } else { 1 }
  place(
    corner,
    dx: dx,
    dy: dy,
    box(
      width: r,
      height: r,
      clip: true,
      place(
        corner,
        dx: sx * (0.5 * r + 0.25pt),
        dy: sy * (0.5 * r + 0.25pt),
        circle(radius: 1.5 * r + 0.25pt, fill: none, stroke: (r + 0.5pt) + bg),
      ),
    ),
  )
}

#let highlight-row(fill: palette.paper-warm, bg: palette.paper, radius: radii.m, ..cells) = {
  let items = cells.pos()
  let last = items.len() - 1
  let ix = spacing.s4
  let iy = spacing.s2 + 1pt
  items.enumerate().map(((i, c)) => table.cell(
    fill: fill,
    context {
      if target() == "html" {
        html.elem("span", attrs: (class: "hl-cell"), c)
      } else {
        if i == 0 {
          _corner-mask(top + left, radius, bg, -ix, -iy)
          _corner-mask(bottom + left, radius, bg, -ix, iy)
        }
        if i == last {
          _corner-mask(top + right, radius, bg, ix, -iy)
          _corner-mask(bottom + right, radius, bg, ix, iy)
        }
        show raw.where(block: false): set box(fill: bg)
        c
      }
    },
  ))
}

#let _field(name, body) = block(above: spacing.s6, below: 0pt, {
  label-text(name)
  v(spacing.s2 + 1pt, weak: true)
  body
})

#let _cover(kicker, title, subtitle, authors, fields, date, logo, logo-width, labels) = page(
  header: none,
  footer: none,
  margin: (x: page-grid.side, top: 30mm, bottom: page-grid.bottom),
  {
    set par(justify: false)
    set text(hyphenate: false)
    let col = page-grid.width - 2 * page-grid.side
    block(width: col, grid(
      columns: (1fr, auto),
      align: (start + top, end + top),
      if kicker != none { label-text(fill: palette.rust, kicker) },
      if logo != none { box(width: logo-width, image(logo, width: 100%)) },
    ))
    v(1fr)
    block(width: 88% * col, {
      set text(font: fonts.display, weight: 600, size: type-size.title, fill: palette.ink)
      set par(leading: _lead(type-size.title, line-height.title))
      title
    })
    if subtitle != none {
      v(spacing.s4)
      block(width: 88% * col, {
        set text(size: type-size.lede, fill: palette.ink-soft)
        set par(leading: _lead(type-size.lede, line-height.lede))
        subtitle
      })
    }
    v(1.6fr)
    if authors.len() > 0 {
      let people = authors.map(a => if type(a) == dictionary { a } else { (name: a) })
      let has-id = people.any(p => p.at("id", default: none) != none)
      let has-mail = people.any(p => p.at("email", default: none) != none)
      let small(body) = text(size: type-size.caption, fill: palette.ink-soft, number-type: "lining", body)
      _field(if people.len() == 1 { labels.author } else { labels.authors }, grid(
        columns: (auto,) + (if has-id { (auto,) } else { () }) + (if has-mail { (auto,) } else { () }),
        column-gutter: spacing.s12,
        row-gutter: spacing.s2 + 1pt,
        align: start + bottom,
        ..people
          .map(p => {
            (_as-content(p.name),)
            if has-id { (small(text(font: fonts.mono, size: 0.92em, _as-content(p.at("id", default: [])))),) }
            if has-mail {
              let m = p.at("email", default: none)
              (small(if m == none { [] } else if type(m) == str { link("mailto:" + m, m) } else { m }),)
            }
          })
          .flatten(),
      ))
    }
    for (name, body) in (if type(fields) == dictionary { fields.pairs() } else { fields }) {
      if body != none { _field(_as-content(name), _as-content(body)) }
    }
    v(1fr)
    if date != none { label-text(date) }
  },
)

#let report(
  course: none,
  lab: none,
  kicker: auto,
  title: none,
  subtitle: none,
  short-title: auto,
  authors: (),
  group: none,
  academic-year: none,
  fields: (),
  date: auto,
  logo: none,
  logo-width: 28mm,
  cover: true,
  contents: false,
  contents-depth: 3,
  heading-numbering: "1.1",
  equation-numbers: "labelled",
  justify: true,
  lang: "en",
  labels: (:),
  body,
) = context {
  let hn = if heading-numbering == "a)" {
    (..n) => if n.pos().len() == 1 { numbering("a)", ..n) } else { numbering("a.1", ..n) }
  } else { heading-numbering }

  if target() == "html" {
    set heading(numbering: hn)
    set math.equation(numbering: "(1)", supplement: [Equation])
    body
  } else {
    let labels = (
      author: [Author],
      authors: [Authors],
      group: [Group],
      academic-year: [Academic year],
      contents: [Contents],
    ) + labels
    let kicker = if kicker != auto { kicker } else {
      let parts = (course, lab).filter(p => p != none).map(_as-content)
      if parts.len() > 0 { parts.join[ · ] } else { none }
    }
    let short-title = if short-title == auto { title } else { short-title }
    let date = if date == auto { datetime.today() } else { date }
    let date = if type(date) == datetime { date.display("[day padding:none] [month repr:long] [year]") } else { date }
    let names = authors
      .map(a => if type(a) == dictionary { a.name } else { a })
      .filter(n => type(n) == str)

    set document(title: title, author: names)

    set page(
      width: page-grid.width,
      height: page-grid.height,
      margin: (x: page-grid.side, top: page-grid.top, bottom: page-grid.bottom),
      fill: palette.paper,
      header: {
        if kicker != none { label-text(kicker) }
        h(1fr)
        if short-title != none { label-text(short-title) }
      },
      footer: align(right, label-text(context counter(page).display())),
    )

    set text(
      font: fonts.text,
      size: type-size.body,
      fill: palette.ink,
      lang: lang,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
      hyphenate: justify,
    )
    set par(leading: _lead(type-size.body, line-height.body), spacing: spacing.s4, justify: justify)
    show strong: set text(weight: 600)
    set footnote.entry(separator: none, clearance: spacing.s8)
    show footnote.entry: set text(size: type-size.note, fill: palette.ink-soft)
    show footnote.entry: set par(leading: _lead(type-size.note, line-height.note), justify: false)
    set footnote(numbering: n => text(fill: palette.rust, weight: 600, str(n)))
    show link: set text(fill: palette.rust)
    show ref: set text(fill: palette.rust)

    let dot(r, fill) = box(width: 2 * r, height: 0.5em, baseline: 0pt, place(left + horizon, circle(radius: r, fill: fill)))
    set list(
      marker: (
        dot(2.1pt, palette.coral),
        box(width: 5pt, height: 0.5em, place(left + horizon, line(length: 5pt, stroke: 0.9pt + palette.ink-soft))),
        dot(1.3pt, palette.ink-soft),
      ),
      indent: 0pt,
      body-indent: spacing.s4,
    )
    set enum(
      numbering: n => text(font: fonts.label, weight: 600, fill: palette.rust, number-type: "lining", str(n) + "."),
      indent: 0pt,
      body-indent: spacing.s4,
    )
    set terms(separator: h(spacing.s4), hanging-indent: spacing.s8)

    set heading(numbering: hn)
    show heading: set text(fill: palette.ink, hyphenate: false)
    show heading: set par(justify: false)
    let number(it) = if it.numbering != none {
      context counter(heading).display(it.numbering)
      h(0.5em)
    }
    show heading.where(level: 1): it => block(above: spacing.s12, below: spacing.s4, sticky: true, {
      set text(font: fonts.display, weight: 600, size: type-size.section)
      set par(leading: _lead(type-size.section, line-height.section))
      number(it)
      it.body
    })
    show heading.where(level: 2): it => block(above: spacing.s8, below: spacing.s4, sticky: true, {
      set text(font: fonts.label, weight: 600, size: type-size.subsection)
      number(it)
      it.body
    })
    show heading: it => if it.level < 3 { it } else {
      block(above: spacing.s6, below: spacing.s2 + 2pt, sticky: true, {
        set text(font: fonts.label, weight: 600, size: type-size.subsubsection)
        number(it)
        it.body
      })
    }

    show math.equation: set text(font: fonts.math, size: 1.06em)
    set math.equation(numbering: "(1)", supplement: [Equation])
    show math.equation.where(block: true): it => {
      if equation-numbers != "all" and it.numbering != none and not it.has("label") {
        counter(math.equation).update(v => v - 1)
        math.equation(it.body, block: true, numbering: none)
      } else { it }
    }
    show math.equation.where(block: true): set block(above: spacing.s6, below: spacing.s6)
    show math.equation.where(block: true): set text(number-type: "lining")

    show raw: set text(font: fonts.mono, fill: palette.ink, hyphenate: false)
    show raw.where(block: true): set text(size: type-size.code)
    show raw.where(block: true): set par(leading: _lead(type-size.code, line-height.code), justify: false)
    show raw.where(block: true): set block(
      width: 100%,
      above: spacing.s8,
      below: spacing.s8,
      inset: (x: spacing.s6, y: spacing.s4),
      fill: palette.paper-warm,
      radius: radii.m,
    )
    show raw.where(block: false): set text(size: 0.86em)
    show raw.where(block: false): set box(fill: palette.paper-warm)
    show raw.where(block: false): it => box(radius: radii.s, inset: (x: 1.5pt), outset: (y: 2pt), it)

    set figure(gap: spacing.s4)
    show figure: set block(above: spacing.s8, below: spacing.s8)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: raw): set figure.caption(position: top)
    show figure.where(kind: raw): set block(breakable: true)
    show figure.caption: it => block(width: 100%, {
      set align(start)
      set text(size: type-size.caption, fill: palette.ink-soft)
      set par(leading: _lead(type-size.caption, line-height.caption), justify: false)
      label-text(fill: palette.rust)[#it.supplement #context it.counter.display(it.numbering)]
      h(0.6em)
      it.body
    })

    set table(
      align: (x, _) => if x == 0 { start } else { end },
      stroke: (_, y) => if y == 0 { (bottom: 0.5pt + palette.ink-soft) } else { none },
      inset: (x: spacing.s4, y: spacing.s2 + 1pt),
    )
    show table: set text(number-type: "lining", number-width: "tabular", hyphenate: false)
    show table: set par(justify: false)
    show table.cell.where(y: 0): set text(font: fonts.label, weight: 600, size: type-size.label, fill: palette.ink-soft)

    show outline.entry.where(level: 1): set text(font: fonts.label, weight: 600)
    show outline.entry.where(level: 1): set block(above: spacing.s6)
    set outline.entry(fill: box(width: 1fr, repeat(gap: 0.3em, text(fill: palette.ink-soft)[.])))

    if cover and (title != none or kicker != none) {
      _cover(
        kicker,
        title,
        subtitle,
        authors,
        ((labels.group, group), (labels.academic-year, academic-year)) + fields,
        date,
        logo,
        logo-width,
        labels,
      )
      counter(page).update(1)
    }
    if contents {
      outline(title: labels.contents, depth: contents-depth)
      pagebreak(weak: true)
    }
    body
  }
}
