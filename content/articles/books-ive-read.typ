#let _reading = json("/data/reading.json")

#let meta = (
  slug: "books-ive-read",
  kind: "article",
  title: "Library and Antilibrary",
  summary: "Books, series and essays I’ve finished, plus the books I want to read.",
  date: datetime(year: 2026, month: 11, day: 7),
  lang: "en-GB",
  authors: ("Pietro Carrucciu",),
  image: "/assets/images/books.png",
  palette: "library",
  draft: false,
  auto-pdf: true,
)

#let body = [
  == Library

  #list(.._reading.finished.map(book => {
    let title = if book.at("goodreads", default: none) != none {
      link(book.goodreads)[_#{book.title}_]
    } else {
      [_#{book.title}_]
    }
    let author = book.at("author", default: none)
    if author != none { [#title — #author] } else { title }
  }))

  == Antilibrary

  #list(.._reading.antilibrary.map(book => {
    let title = if book.at("goodreads", default: none) != none {
      link(book.goodreads)[_#{book.title}_]
    } else {
      [_#{book.title}_]
    }
    let author = book.at("author", default: none)
    if author != none { [#title — #author] } else { title }
  }))

  == Literary works

  #list(.._reading.literary.map(book => {
    let title = if book.at("goodreads", default: none) != none {
      link(book.goodreads)[_#{book.title}_]
    } else {
      [_#{book.title}_]
    }
    let author = book.at("author", default: none)
    if author != none { [#title — #author] } else { title }
  }))
]
