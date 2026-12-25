// Homepage content rendered inside page-shell.

#import "/lib/config.typ": site
#import "/lib/html-layout.typ": primary-links-bar, entry-list

#let _reading = json("/data/reading.json")

#let _book-title(book) = {
  if book.at("goodreads", default: none) != none {
    html.elem("a", attrs: (href: book.goodreads), html.elem("em", book.title))
  } else {
    html.elem("em", book.title)
  }
}

#let home-content(papers, articles) = {
  html.elem("section", attrs: (class: "hero"), {
    html.elem("img", attrs: (
      class: "hero-photo",
      src: "/assets/figures/pietro-carrucciu.webp",
      alt: "Pietro Carrucciu outdoors holding a Minecraft pickaxe",
      width: "112",
      height: "112",
    ))
    html.elem("div", attrs: (class: "hero-text"), {
      html.elem("h1", site.name)
      html.elem("p", attrs: (class: "hero-handle"), [aka #html.elem("em", site.handle)])
      html.elem("p", attrs: (class: "hero-bio"), [
        I’m a master’s student in *Computer Science and Engineering at Politecnico di Milano* and a graduate researcher at *NECSTLab*.
      ])
      primary-links-bar()
    })
  })

  html.elem("section", {
    html.elem("div", attrs: (class: "section-heading"), {
      html.elem("h2", [What I’m working on])
    })
    html.elem("ul", {
      html.elem("li", [
        *Language models and sensor data:* At NECSTLab, I’m studying how to encode sensor time series for language models that can help make sense of health data and translate this understanding into actionable insights. Under Professor Maurizio Magarini and PhD Arek Berc Gokdag.
      ])
      html.elem("li", [
        #link("https://stondelli.it/pavullmo")[*Italian Pretrain Dataset and SLM*]: we are building an all-Italian, high-quality pretrain dataset and training a companion small language model in the 50–100M parameter range. Currently cooking the data pipeline.
      ])
    })
  })

  html.elem("section", {
    html.elem("div", attrs: (class: "section-heading"), {
      html.elem("h2", [Papers])
      html.elem("a", attrs: (href: "/papers/"), [All papers →])
    })
    entry-list(papers.slice(0, calc.min(3, papers.len())))
  })

  html.elem("section", {
    html.elem("div", attrs: (class: "section-heading"), {
      html.elem("h2", [Recent articles])
      html.elem("a", attrs: (href: "/articles/"), [All articles →])
    })
    entry-list(articles.slice(0, calc.min(3, articles.len())))
  })

  html.elem("section", {
    html.elem("div", attrs: (class: "section-heading"), {
      html.elem("h2", [Reading])
      html.elem("a", attrs: (href: "/articles/books-ive-read/"), [Library & Antilibrary →])
    })
    let current = _reading.currently
    html.elem("p", {
      [I’m currently reading ]
      for (i, book) in current.enumerate() {
        if i > 0 {
          if i == current.len() - 1 { [ and ] } else { [, ] }
        }
        _book-title(book)
      }
      [.]
    })
  })
}
