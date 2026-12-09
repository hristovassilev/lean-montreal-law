# The water bylaw names nine older instruments in its repeal clause

The [citywide water bylaw, 13-023](https://montreal.ca/reglements-municipaux/recherche/60d7d563fd65310dcd59ec6b), art. 30, p. 10, lists nine older municipal instruments. Six entries repeal selected provisions. Three repeal entire bylaws, from Île-Bizard (416), Pierrefonds (835) and Saint-Léonard (2084). The opening paragraph also has a general clause concerning older, conflicting or less restrictive provisions. No attempt was made to enumerate the effects of that clause.

The [city’s catalogue record](../data/catalogue.csv) for 13-023, ID `60d7d563fd65310dcd59ec6b`, has **one** outgoing `modifiedBylaws` ID, `60d76082fd653100ed577c39`. It identifies Montréal bylaw C-1.1, the instrument named in art. 30(1°). **Counting the catalogue links alone would hide eight of the nine named instruments.** Repeal and amendment are different operations. This comparison does not establish a catalogue error or any historical bylaw’s current status.

## Scope and evidence

Use the French *Codification 13-023 20171003* attachment on the city record. The record listed the amendment 13-023-1 and this consolidation when reviewed on December 8, 2026. The 12-page PDF is an administrative reading aid. Articles 1–30 appear on pp. 1–10 and include insertions 24.1 and 24.2. The full-text article inventory includes **32 headings**, eight internal article destinations and eleven explicitly external article-citation groups inside the numbered body. None of the eight internal destinations refers to an absent or visibly repealed article. One of the eight is art. 27’s reference to itself. Reading a reference to art. 19 does not imply that all of its paragraphs are incorporated.

The audit excludes the enabling-law references in the preamble, amendment history, paragraph-only references, non-article references and the Annex A form on pp. 11–12. Art. 24 points to the annex. That link is outside the article graph. The comparison with the catalogue is a separate observation. The Lean proofs cover the article and named-repeal records.

- [Article headings and printed pages](../results/bylaw-inventory-water-articles.csv)
- [Internal article references](../results/bylaw-inventory-water-references.csv) and [external citation groups](../results/bylaw-inventory-water-external.csv)
- [Nine instruments named in art. 30](../results/bylaw-inventory-water-repeals.csv)
- [Summary](../results/bylaw-inventory-water.json) and [Lean inventory checks](../MontrealLaw/BylawInventory.lean)

## Reproduction

The [inventory tool](../tools/bylaw_inventory.py) checks the downloaded PDF against SHA-256 `18935d62a2bd940856dd8182825b2ee5cc59dfda8278d27c9f29b66e337d06ae`. It uses Python 3.9+ and PyMuPDF 1.26.5.

```sh
python tools/bylaw_inventory.py /path/to/water.pdf
lake env lean MontrealLaw/BylawInventory.lean
python tools/bylaw_inventory.py /path/to/another-text-pdf.pdf --candidate
```

The default compares byte-for-byte against the six generated files. For each of the nine items in art. 30, Python reads the printed instrument identifier and whether the grammatical object of the repeal is selected articles or the whole bylaw. The territories come from a manual transcription. Lean counts and filters the resulting records. Determining which earlier provisions fall within the opening general clause requires a separate legal comparison. Use `--write` to regenerate. Candidate mode lists possible numbered headings from another French text PDF for human review. It cannot distinguish all paragraph and table numbers from article headings, handle scanned text, or infer whether a cross-reference is internal. Only the pinned water edition has been reviewed for this tool. For the separately reviewed housing inventory, see [03-096](articles.md).
