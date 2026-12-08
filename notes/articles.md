# Three fire-safety clauses still cite a rule repealed in 2012

Open [the city’s record for bylaw 03-096](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) and select the French administrative consolidation dated September 1, 2026. Page numbers below are printed on its 33 pages. The city labels the consolidation an unofficial reading aid. The [original fire-prevention bylaw 12-005, art. 10, p. 3](https://ville.montreal.qc.ca/pls/portal/docs/PAGE/ARROND_CDN_EN/MEDIA/DOCUMENTS/REGLEMENT_SUR_LA_PREVENTION_DES_INCENDIES_12-005.PDF#page=3) independently confirms that council repealed arts. 64.45 through 64.50 in 2012.

| Where in 03-096 | What the cross-reference does |
| --- | --- |
| Art. 64.11(3°), p. 20 | In a provision about an exit stair enclosure, the corridor smoke-detector condition refers to a fire alarm system that already exists or that art. 64.45 requires. |
| Art. 64.22(1°), p. 22 | In a provision about certain older secondary stairs, the stairwell detector condition uses the same existing-or-required test. |
| Art. 64.28(1°), p. 23 | An exception for certain dead-end corridors in noncombustible buildings expressly requires an alarm system and cites art. 64.45 in a “despite” clause. |
| Art. 64.45, p. 28 | The heading remains, marked repealed. It no longer supplies the rule invoked by those references. |

**Why this matters.** A test that only checks whether each destination number exists gives this bylaw a clean result. A second test that asks whether the destination still contains substantive text flags all three references. Each warrants review in context. For example, art. 64.28 states an alarm condition in its own words, and arts. 64.29–64.31 incorporate its three conditions. Nothing in this audit establishes that any current alarm obligation has lapsed. Chapter X.1 has a restricted scope under art. 6.1. Other fire and building rules are outside the model.

The archive helps date the finding. [The June 2011 consolidation](https://ville.montreal.qc.ca/pls/portal/docs/PAGE/ARROND_CDN_EN/MEDIA/DOCUMENTS/REGLEMENT_SALUBRITEENTRETIENSECURITE-LOGEMENTS_MTL.PDF#page=30) shows that art. 64.45 formerly set conditions for installing a detection and alarm system. [The June 2012 consolidation](https://ville.montreal.qc.ca/pls/portal/docs/PAGE/ARROND_OUT_FR/MEDIA/DOCUMENTS/REGLEMENT_03-096_2012.PDF) already contains the three references alongside the repeal marker.

## What was counted

The [article inventory](../data/articles.csv) contains **149 unique numbered headings**, including inserted numbers such as 25.0.1 and eight headings marked repealed (64.43 through 64.50). The [internal reference table](../data/articles-references.csv) has **74 destination occurrences** across **72 distinct ordered source–target pairs**. This total expands three inclusive ranges in printed order and counts five previous-, next- or current-article references. Repeated mentions are retained. For example, art. 25.0.1 points to art. 64.61 on two different pages. The [five external citation groups](../data/articles-external.csv) in numbered provisions are separated, including the citation of Québec’s Civil Code in art. 18 and old municipal bylaws in arts. 67 and 69.

The inventory covers every numbered heading in the pinned PDF. A second implementation using pypdf 6.7.1 produced the same sequence of headings page by page. The reference audit covers explicit article-level wording inside numbered provisions. It omits chapter-only references, individual answers about cited subparagraphs, implied relationships, references to whole instruments, the two enabling-law citations in the preamble and amendment-history credits. For example, art. 5.1 lists selected paragraphs of art. 25, so the recorded destination is 25 and the edge does not assert that all of art. 25 applies. The PDF ends with an amendment history, without a separate annex of numbered articles. The [machine-readable findings](../results/articles.json) and [Lean file](../MontrealLaw/Articles.lean) report what follows from these extracted records. Lean does not certify the PDF extraction or decide legal effect.

## Reproduce the audit

Download the dated French consolidation from the city record. Its SHA-256 is `77534d18ceb6d4fa7cbc37b47872e475a72c88187b29948c6f88e7118cba30a2`. If the registry replaces the file, the extractor stops on different bytes. The repository includes the derived findings and page numbers only.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install PyMuPDF==1.26.5
python tools/articles.py /path/to/03-096.pdf
lake env lean MontrealLaw/Articles.lean
```

The Python command checks byte-for-byte agreement with the five generated files. Use `--write` to regenerate them. The Lean checks cover unique headings, inventory counts, absent destinations and the exact list of references to repealed articles.
