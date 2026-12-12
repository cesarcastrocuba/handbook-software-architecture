TOOLKIT ?= handbookforge
CHECK_FLAGS ?=
COMMIT ?= $(shell git rev-parse HEAD)
OUTPUT ?= ../dist
BUILD_FLAGS ?=

.PHONY: check full build context

# Fast checks: descriptor, reading order and cross-reference gate.
check:
	$(TOOLKIT) --root . check $(CHECK_FLAGS)
	python3 scripts/render_diagrams.py --check

# Full check: fast checks plus a real seven-file local build. Requires Quarto 1.11.9 and pdfinfo.
full: check build

# The build also runs manuscript validation before rendering.
build: check
	$(TOOLKIT) build-book --repo . --commit $(COMMIT) --output $(OUTPUT) --mode chapter $(BUILD_FLAGS)

# Book card and chapter summaries in _build/context (ignored by Git): read them, and the other
# books' cards in the library's llms.txt, before writing a cross-book reference.
context:
	$(TOOLKIT) --root . context book
