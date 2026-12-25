// Dual-target authoring helpers for HTML and PDF output.

#let _to-static-path(path) = {
  if path.starts-with("/assets/") {
    "/static/" + path.slice(8)
  } else {
    path
  }
}

#let fig(path, caption: none, alt: "", small: false) = context {
  let is-remote = path.starts-with("http://") or path.starts-with("https://")
  let cls = if small { "fig fig-small" } else { "fig" }
  if target() == "html" {
    html.elem("figure", attrs: (class: cls), {
      html.elem("img", attrs: (src: path, alt: alt, loading: "lazy"))
      if caption != none {
        html.elem("figcaption", caption)
      }
    })
  } else {
    if is-remote {
      figure(
        block(
          width: 100%,
          inset: 10pt,
          stroke: 0.5pt + luma(180),
          radius: 3pt,
          align(center)[
            #text(size: 9pt, fill: luma(90))[
              _External figure:_ #link(path)[#alt]
            ]
          ],
        ),
        caption: caption,
        kind: image,
        supplement: [Figure],
      )
    } else {
      let w = if small { 55% } else { 90% }
      figure(
        image(_to-static-path(path), width: w),
        caption: caption,
      )
    }
  }
}

#let sidenote(body) = footnote(body)

#let diagram(body, caption: none) = context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "fig fig-diagram"), {
      html.frame(body)
      if caption != none {
        html.elem("figcaption", caption)
      }
    })
  } else {
    figure(body, caption: caption)
  }
}

#let callout(title: none, body) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "callout"), {
      if title != none {
        html.elem("p", attrs: (class: "callout-title"), title)
      }
      body
    })
  } else {
    block(
      width: 100%,
      inset: (left: 12pt, right: 10pt, y: 8pt),
      stroke: (left: 2pt + rgb("#733b6e")),
      fill: luma(247),
      breakable: true,
      {
        if title != none {
          text(weight: "bold")[#title]
          linebreak()
        }
        body
      },
    )
  }
}

#let quote-block(body, attribution: none) = context {
  if target() == "html" {
    html.elem("blockquote", {
      body
      if attribution != none {
        html.elem("footer", html.elem("cite", attribution))
      }
    })
  } else {
    pad(left: 1.2em, right: 1.2em, top: 0.4em, bottom: 0.4em, {
      set text(style: "italic", fill: luma(50))
      block(stroke: (left: 1.5pt + luma(190)), inset: (left: 10pt), {
        body
        if attribution != none {
          parbreak()
          text(style: "normal", size: 9pt, fill: luma(90))[— #attribution]
        }
      })
    })
  }
}

#let tbl(caption: none, ..args) = context {
  if target() == "html" {
    figure(table(..args), caption: caption, kind: table, supplement: [Table])
  } else {
    figure(table(..args), caption: caption, kind: table, supplement: [Table])
  }
}
