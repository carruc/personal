#let meta = (
  slug: "creactive-guide",
  kind: "article",
  title: "Be CREACTIVE",
  summary: "Page that gets you up to speed in making sufficiently nice docs.",
  date: datetime(year: 2025, month: 10, day: 22),
  lang: "en-GB",
  authors: ("Pietro Carrucciu",),
  image: "/assets/images/creactive.png",
  palette: "studio",
  draft: false,
  auto-pdf: true,
)

#let body = [
  == The CREACTIVE Working Guide

  _Or Pietro’s tools, frameworks and practices to create *any* type of *media* *efficiently* and *effectively*._ Why Cre-Active? *Creative + Active* = Give enough space to your creative process, but avoid analysis-paralysis. This guide will provide you with beginner and expert tools to bring on your work.

  === What’s covered in this guide:

  You’re probably in charge of creating one of the following products:

  - a Report, a Paper, or an Article;
  - a Presentation Deck;
  - an informal text document;
  - an arbitrary informative graphic;

  I’ll structure this guide by writing a chapter for each of those points, following the order above.

  === Formal Documents

  My go-to app for writing _Docs, Reports and Articles_ that look good to everyone (zoomers to boomers) is #link("http://overleaf.com")[overleaf.com]. Specifically, I have found myself returning to:

  - the #link("https://www.overleaf.com/read/gmrxbjvvqzvg#823f60")[IEEE Conference Template], a two-column IEEE-style document with authors, sections and bibliographic information;
  - #link("https://www.overleaf.com/read/tgkxwpzmtbbh#b3559f")[carruc’s Book Template] (credits to Yoshua Bengio and Mattia Puddu), which is pretty self-explanatory. Requires additional setup time if you want different styles for the main components, but helps a lot in applying _divide-et-impera_ principles to writing. There are different `.tex` files for styles, fonts, images, and chapters — making everything super tidy.
  - #link("https://www.overleaf.com/read/gpsjscxjvpxc#94bdd1")[carruc’s CS Resume Template] for your applications!

  Remember, if you’re lazy and don’t know how to do something on LaTeX, ask Claude/Perplexity/etc.

  === Pitch Decks

  Unfortunately, PowerPoint. One of the few too-good-to-ignore Microsoft apps.

  My simple guide is:

  + Choose a *chunky font* for your *titles* and a _sleek font_ for _everything_ else; both Sans Serif (they just look better on normal PPTs). My go-tos are a *Grotesque* font for the former and a _Neo Grotesque_ font for the latter. Example: #link("https://fonts.google.com/specimen/Unbounded")[*Unbounded*] + #link("https://fonts.google.com/specimen/Inter+Tight?query=inter")[Inter Tight]

    Sources for OPEN fonts: #link("https://fonts.google.com/")[Google Fonts], #link("https://www.awwwards.com/awwwards/collections/free-fonts/")[Awwwards], #link("https://bestfreefonts.com/")[Best Free Fonts], #link("https://open-foundry.com/fonts")[Open Foundry], #link("https://usemodify.com/")[Use&Modify], #link("https://www.are.na/frederic-brodbeck/open-source-typefaces")[open source typefaces collection]

  + Choose ONE catchy colour, dark enough to provide *contrast* as a background. You can browse them on #link("https://coolors.co/palettes/trending")[Coloors].

  + Make/Find two fancy _noise gradient backgrounds_. Make one white, one black and one coloured, with the same pattern. Some sources: #link("https://unsplash.com/s/photos/grainy-gradient")[Unsplash], #link("https://www.freepik.com/free-photos-vectors/grainy-gradient")[Freepik]. To edit them and tinker, I suggest using #link("http://photopea.com")[photopea.com].

  + Voilà: you’re ready to make a clean pitch deck to raise 80 thousand bajillions of dollars.

  === Informal Documents

  Google Docs is absolutely okay for these. I created a Markdown Formatted preset #link("https://docs.google.com/document/d/14f2e3mRNGZvZmaZyUypNv_SY-gpKqD_VEjtFzV5zISY/edit?usp=sharing")[right here]!

  === Anything Else

  I have often used #link("http://whimsical.com")[Whimsical] to make cute infographics. Results are neat but exporting images leads to having a watermark in the bottom right corner. Another nice piece of software is #link("https://miro.com/")[Miro].

  For software diagrams: #link("http://Diagrams.net")[Diagrams.net]. No stylish aesthetics but you get what you pay for.
]
