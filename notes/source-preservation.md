# Recovering the source editions

The [source manifest](../data/source-manifest.json) identifies 19 files used in the legal-text checks by their exact byte count, SHA-256 digest, publisher and edition. Six are inputs to the extraction programs. The other thirteen support the legal and historical comparisons. The project also preserves the full, unchanged [municipal catalogue](../data/catalogue.csv) under its published open-data licence.

The maintainer retained a separate ZIP of all 19 original downloads. The public repository contains the manifest, derived evidence and code. It does not redistribute those 19 documents under its software licence. Open a publisher link in the manifest, select the named edition or original enactment and save it under the manifest filename. A different PDF at the same URL can be a later consolidation. Keep the original when its hash matches.

To verify a folder or ZIP of recovered files, run one of the following commands.

```sh
python3 tools/verify_sources.py /path/to/source-folder
python3 tools/verify_sources.py /path/to/source-editions.zip
python3 tools/verify_sources.py --extractors-only /path/to/source-folder
```

To reproduce the PDF and EPUB outputs from those six inputs, install the version of PyMuPDF in the subject notes. Run these commands from the repository root, with S set to the source directory.

```sh
S=/path/to/source-folder
python3 tools/articles.py "$S/housing-2026.pdf"
python3 tools/bylaw_inventory.py "$S/water-2017.pdf"
python3 tools/traffic.py "$S/traffic-2001.pdf" "$S/traffic-mhm-2023.pdf"
python3 tools/charter.py "$S/charter-fr.epub" "$S/charter-en.epub" --check
python3 tools/charter-links.py "$S/charter-fr.epub" "$S/charter-en.epub" --check
```

A successful run compares the generated outputs with the committed files. The offline checks rebuild the catalogue from the committed municipal CSV, check the Lean modules, and test the committed subject inventories and reports. A separate CI job retrieves the four edition-specific City PDF attachments identified by `download_url` in the manifest and replays their extraction. The Charter EPUB URLs may be updated in place; use bytes matching the recorded hashes to replay those two extractions. A matching hash identifies the edition. Current legal effect requires a separate check of enactment, amendments and scope.


The 19-file pack predates the standalone [initiative consolidation](initiative.md#sources-and-limits). It also excludes the live HTML resident guides, the population decree and other documents linked for context. The Sud-Ouest comparison includes a dated screenshot. For the other guides, the notes give the observed wording and review date; subsequent web edits may affect independent verification of what the page said that day.
