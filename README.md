# Software Architecture Handbook

A vendor-neutral guide to the internal structure of a software system: principles, styles, modularity, domain design, distributed design, quality built in and evolution, from design decisions to code.

## Read the book

- Online: <https://cesarcastrocuba.github.io/handbook-software-architecture/>
- On GitHub, as Markdown with its figures: the [`read` branch](https://github.com/cesarcastrocuba/handbook-software-architecture/tree/read) (from edition 1.0.1).
- PDF, Word, HTML and Markdown editions: the [latest release](https://github.com/cesarcastrocuba/handbook-software-architecture/releases/latest).
- Companion handbooks: the [*Solutions Architecture Handbook*](https://github.com/cesarcastrocuba/handbook-solutions-architecture) and the
  [*Enterprise Architecture Handbook*](https://github.com/cesarcastrocuba/handbook-enterprise-architecture). The three books link to each other section by section.
- Worked software architecture cases built from this book: [docforge-software-architecture](https://github.com/cesarcastrocuba/docforge-software-architecture).
- All handbooks: the [Handbook Hub](https://cesarcastrocuba.github.io/handbooks-hub/).

The book is built with the [HandbookForge](https://github.com/cesarcastrocuba/handbookforge) toolkit and the standard
profile at the exact versions pinned in [`book.yaml`](book.yaml); the edition version is in
[`publishing/metadata.yaml`](publishing/metadata.yaml).

## Overview

- Contributor rules: [`AGENTS.md`](AGENTS.md).
- Licensing and attribution: [`NOTICE.md`](NOTICE.md).
- Canonical manuscript sources live under `manuscript/`.

## Development and checks

Install the pinned toolkit in a local virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install --upgrade pip
python3 -m pip install -r requirements.txt
make check
```

`make check` validates the book descriptor, reading order, and cross-references.
`make full` additionally renders and verifies all editions locally.
`make context` writes the book card and chapter summaries into `_build/context/` (not committed).
