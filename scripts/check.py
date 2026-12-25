#!/usr/bin/env python3
"""Zero-dependency integrity checker for the Typst-built _site output."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit


class LinkExtractor(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.refs: list[tuple[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        for name, value in attrs:
            if name in ("href", "src") and value:
                self.refs.append((tag, value))


def resolve_internal(site_dir: Path, page_path: Path, ref: str) -> Path | None:
    parsed = urlsplit(ref)
    if parsed.scheme or parsed.netloc:
        return None
    raw_path = unquote(parsed.path)
    if not raw_path:
        return page_path

    if raw_path.startswith("/"):
        target = site_dir / raw_path.lstrip("/")
    else:
        target = (page_path.parent / raw_path).resolve()
        try:
            target.relative_to(site_dir.resolve())
        except ValueError:
            return target  # Escapes site root; will fail existence check if missing

    if raw_path.endswith("/"):
        return target / "index.html"
    if target.is_dir():
        return target / "index.html"
    return target


def main() -> int:
    site_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "_site").resolve()
    errors: list[str] = []

    if not site_dir.is_dir():
        print(f"ERROR: output directory not found: {site_dir}")
        return 1

    required = [
        "CNAME",
        ".nojekyll",
        "index.html",
        "papers/index.html",
        "articles/index.html",
        "404.html",
        "feed.xml",
        "sitemap.xml",
        "assets/style.css",
        "assets/theme.js",
        "assets/favicon.svg",
    ]
    for rel in required:
        if not (site_dir / rel).is_file():
            errors.append(f"Missing required file: {rel}")

    cname = site_dir / "CNAME"
    if cname.is_file() and cname.read_text(encoding="utf-8").strip() != "carruc.eu":
        errors.append(f"Unexpected CNAME content: {cname.read_text(encoding='utf-8').strip()!r}")

    expected_pdfs = [
        "papers/tortellmini.pdf",
        "papers/uwb-localisation.pdf",
        "articles/contro-teoria-gene-egoista.pdf",
        "articles/creactive-guide.pdf",
        "articles/books-ive-read.pdf",
        "assets/papers/uwb-report.pdf",
    ]
    for rel in expected_pdfs:
        pdf_path = site_dir / rel
        if not pdf_path.is_file():
            errors.append(f"Missing PDF: {rel}")
        else:
            header = pdf_path.read_bytes()[:5]
            if header != b"%PDF-":
                errors.append(f"Invalid PDF header in {rel}: {header!r}")

    # Ensure native Typst report HTML externalizes images instead of base64-inlining them
    tortellmini_html = site_dir / "papers/tortellmini/index.html"
    if not tortellmini_html.is_file():
        errors.append("Missing HTML page: papers/tortellmini/index.html")
    elif tortellmini_html.stat().st_size >= 200_000:
        errors.append(
            f"papers/tortellmini/index.html unexpectedly large "
            f"({tortellmini_html.stat().st_size} bytes); images may be base64-inlined"
        )

    # Validate XML files
    for xml_rel in ("feed.xml", "sitemap.xml"):
        xml_path = site_dir / xml_rel
        if xml_path.is_file():
            try:
                content = xml_path.read_text(encoding="utf-8")
                ET.fromstring(content)
                if "sulla-ruminazione" in content:
                    errors.append(f"Draft slug 'sulla-ruminazione' leaked into {xml_rel}")
            except ET.ParseError as exc:
                errors.append(f"Invalid XML in {xml_rel}: {exc}")

    # Ensure draft output is excluded from production build
    for draft_rel in (
        "articles/sulla-ruminazione/index.html",
        "articles/sulla-ruminazione.pdf",
    ):
        if (site_dir / draft_rel).exists():
            errors.append(f"Draft output leaked into production build: {draft_rel}")

    # Check internal links and asset references across all HTML files
    html_files = sorted(site_dir.rglob("*.html"))
    if not html_files:
        errors.append("No HTML files generated")

    checked_refs = 0
    for html_path in html_files:
        parser = LinkExtractor()
        parser.feed(html_path.read_text(encoding="utf-8"))
        for tag, ref in parser.refs:
            if ref.startswith(("#", "mailto:", "tel:", "data:", "javascript:")):
                continue
            resolved = resolve_internal(site_dir, html_path, ref)
            if resolved is None:
                continue
            checked_refs += 1
            if not resolved.is_file():
                rel_src = html_path.relative_to(site_dir)
                errors.append(f"Broken {tag} reference in {rel_src}: {ref}")

    if errors:
        print(f"CHECK FAILED ({len(errors)} error(s)):")
        for err in errors:
            print(f"  - {err}")
        return 1

    print(
        f"CHECK PASSED: {len(html_files)} HTML pages, "
        f"{len(expected_pdfs)} PDFs, {checked_refs} internal refs verified."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
