# carruc.eu

Personal website of Pietro Carrucciu, built as a pure **Typst 0.15** multi-file bundle (`--features bundle,html --format bundle`).

Every paper and article is authored once in `.typ` and compiled into both:
- a clean HTML page (`/papers/<slug>/` or `/articles/<slug>/`) with native MathML equations, footnotes, and a Table of Contents, and
- a typeset A4 PDF (`/papers/<slug>.pdf` or `/articles/<slug>.pdf`).

No Node.js or external static site generator is required.

## Requirements

- [Typst 0.15.1](https://github.com/typst/typst/releases/tag/v0.15.1)
- Python 3 (stdlib only, for `scripts/check.py`)

## Local commands

```sh
make build   # compile production output into _site/
make dev     # live-reload watch build (drafts excluded)
make drafts  # live-reload watch build including drafts
make check   # build + verify links, PDFs, XML feeds, and draft exclusion
make clean   # remove _site/
```

## Project layout

- `site.typ` — root bundle manifest registering assets, pages, feeds, and paired PDFs
- `lib/config.typ` — site metadata, primary/secondary links, date & slug helpers
- `lib/components.typ` — dual-target helpers (`fig`, `tbl`, `diagram`, `callout`, `quote-block`, `sidenote`)
- `lib/palettes.typ` — per-document light/dark color palettes (`default`, `craken`, `radar`, `botanical`, `studio`, `library`, or custom `(light: ..., dark: ...)`)
- `lib/adapters/craken.typ` — target-aware adapter for native `@preview/craken-report:0.1.0` reports
- `lib/html-layout.typ` — HTML shell, navigation, entry listings, article TOC, footnotes, and dynamic palette injection
- `lib/pdf-layout.typ` — academic A4 PDF template (Libertinus Serif)
- `lib/feeds.typ` — pure-Typst RSS 2.0 (`feed.xml`) and `sitemap.xml` generators
- `content/home.typ` — homepage content
- `content/papers/` — research papers and technical reports
- `content/articles/` — essays, guides, and reading notes
- `data/reading.json` — reading library read natively via Typst's `json()`
- `static/` — CSS, minimal theme toggle JS, self-hosted fonts, figures, images, static PDFs
- `scripts/check.py` — automated output integrity checker

## Adding a paper or article

1. Create `content/papers/my-slug.typ` (or `content/articles/my-slug.typ`):

   ```typst
   #import "/lib/components.typ": fig, tbl, diagram, callout, quote-block

   #let meta = (
     slug: "my-slug",
     kind: "paper", // or "article"
     title: "My Paper Title",
     summary: "Short abstract shown in listings, metadata, and the PDF title block.",
     date: datetime(year: 2026, month: 12, day: 25),
     lang: "en-GB", // or "it"
     authors: ("Pietro Carrucciu",),
     draft: false,
     auto-pdf: true,
     links: (
       // Optional: report, dataset, code, arxiv
     ),
   )

   #let body = [
     == Introduction
     Prose, math $x_t in RR^d$, footnotes#footnote[Rendered as notes in HTML and footnotes in PDF.], and citations.
   ]
   ```

2. Import and add it to `all-papers` or `all-articles` in `site.typ`.
3. Put any local figures in `static/figures/` and register them via `#asset(...)` in `site.typ` (referenced as `/assets/figures/...`).
4. Run `make check` to build and verify.

## Native Typst reports & per-document palettes

Any entry's `meta` can set `palette: "<preset>"` (or a custom `(light: (...), dark: (...))` dictionary of CSS token overrides) so opening that document shifts the site's light and dark color scheme automatically.

Standalone Typst reports (like `content/papers/tortellmini/`) can be included directly via `body = include "report.typ"` with:
- `pdf-template: "native"` — skips bundle PDF emission so `make build` compiles `content/papers/<slug>/report.typ` standalone (preserving its own cover, TOC, styles, and isolated labels/`@ref`s/bibliographies)
- `asset-base: "/assets/papers/<slug>/"` — rewrites native `#image("figures/...")` calls to external bundled `<img>` assets in HTML mode
- `heading-offset: 1` — maps top-level `= Section` headings to `<h2>` inside the web page shell

## Deployment

Pushes to `main` (or `master`) build and deploy `_site/` to GitHub Pages via `.github/workflows/static.yml`, pinned to Typst `0.15.1`.
