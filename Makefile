TYPST ?= typst
OUT ?= _site
FLAGS = --features bundle,html --format bundle

.PHONY: build pdfs dev drafts check clean

build:
	rm -rf $(OUT)
	$(TYPST) compile $(FLAGS) site.typ $(OUT)
	@for f in content/papers/*/report.typ; do \
		[ -f "$$f" ] || continue; \
		slug=$$(basename "$$(dirname "$$f")"); \
		$(TYPST) compile --root . "$$f" "$(OUT)/papers/$$slug.pdf"; \
	done

pdfs:
	@mkdir -p $(OUT)/papers
	@for f in content/papers/*/report.typ; do \
		[ -f "$$f" ] || continue; \
		slug=$$(basename "$$(dirname "$$f")"); \
		$(TYPST) compile --root . "$$f" "$(OUT)/papers/$$slug.pdf"; \
	done

dev:
	$(TYPST) watch $(FLAGS) site.typ $(OUT)

drafts:
	$(TYPST) watch $(FLAGS) --input drafts=true site.typ $(OUT)

check: build
	python3 scripts/check.py $(OUT)

clean:
	rm -rf $(OUT)
