// Pure-Typst RSS 2.0 and sitemap.xml generators.

#import "config.typ": entry-url, abs-url, rfc2822-date, xml-escape, sort-entries

#let build-rss(site, entries) = {
  let published = sort-entries(entries.filter(e => not e.meta.at("draft", default: false)))
  let items = published.map(e => {
    let m = e.meta
    let link = abs-url(entry-url(m))
    (
      "    <item>",
      "      <title>" + xml-escape(m.title) + "</title>",
      "      <link>" + xml-escape(link) + "</link>",
      "      <guid>" + xml-escape(link) + "</guid>",
      "      <description>" + xml-escape(m.summary) + "</description>",
      "      <pubDate>" + rfc2822-date(m.date) + "</pubDate>",
      "    </item>",
    ).join("\n")
  }).join("\n")

  (
    "<?xml version=\"1.0\" encoding=\"utf-8\"?>",
    "<rss version=\"2.0\">",
    "  <channel>",
    "    <title>" + xml-escape(site.name + " — Papers & Articles") + "</title>",
    "    <link>" + xml-escape(site.url) + "/</link>",
    "    <description>" + xml-escape(site.description) + "</description>",
    "    <language>en-GB</language>",
    items,
    "  </channel>",
    "</rss>",
    "",
  ).join("\n")
}

#let build-sitemap(site, paths) = {
  let urls = paths.map(p => {
    "  <url><loc>" + xml-escape(abs-url(p)) + "</loc></url>"
  }).join("\n")

  (
    "<?xml version=\"1.0\" encoding=\"utf-8\"?>",
    "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">",
    urls,
    "</urlset>",
    "",
  ).join("\n")
}
