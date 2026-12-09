# Three fire-safety clauses still cite a rule repealed in 2012

Open [the city’s record for bylaw 03-096](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) and select the French administrative consolidation dated September 1, 2026. Page numbers below count from the first page of each PDF. The 2026 consolidation has 33 pages. The city labels the consolidation an unofficial reading aid. The [original fire-prevention bylaw 12-005, art. 10, PDF p. 3](https://montreal.ca/reglements-municipaux/recherche/60d7d01efd65318b1959d2be) independently confirms that council repealed arts. 64.45 through 64.50 in 2012.

| Where in 03-096 | What the cross-reference does |
| --- | --- |
| Art. 64.11(3°), p. 20 | In a provision about an exit stair enclosure, the corridor smoke-detector condition refers to a fire alarm system that already exists or that art. 64.45 requires. |
| Art. 64.22(1°), p. 22 | In a provision about certain older secondary stairs, the stairwell detector condition uses the same existing-or-required test. |
| Art. 64.28(1°), p. 23 | An exception for certain dead-end corridors in noncombustible buildings expressly requires an alarm system and cites art. 64.45 in a “despite” clause. |
| Art. 64.45, p. 28 | The heading remains, marked repealed. It no longer supplies the rule invoked by those references. |

All 74 extracted references resolve to printed headings. Looking up the repeal marker on each target flags these three occurrences. The enacted repeal supplies the historical basis for calling the references stale. Reading each clause establishes what the reference does there.

The [enacted 2009 amendment 03-096-3, art. 14](https://montreal.ca/reglements-municipaux/recherche/60d7c5acfd65311a2d599d13) supplies the original wording. In the register choose **Texte réglementaire**. PDF pp. 7 and 9 contain the three references and p. 14 introduces the detection and alarm system requirements in art. 64.45. The later [June 22, 2012 consolidation in the City’s Supreme Court filing](https://www.scc-csc.ca/pdf/case-documents/35971/FM030_Intervenante_Ville-de-Montr%C3%A9al.pdf#page=45) retains the references (filing PDF pp. 36, 39–40) and marks 64.45 repealed (p. 45). The filing reproduces the municipal document. It does not establish that a court ruled on these provisions.

## What follows for the exceptions

In arts. 64.11(3°) and 64.22(1°), an existing alarm system is an independent reason the specified smoke detectors must be connected when relying on the exception. The model leaves open any requirement attributed to art. 64.45. Lean proves that, if a system already exists, the detector connection condition applies for either value of that disputed input. Article 64.11 specifies the corridor leading to the stair. Article 64.22 specifies the stair enclosure.

For a dead-end corridor that serves as the only access to the two required exits, art. 64.28(1°) expressly requires the alarm system. Arts. 64.29–64.31 incorporate that condition along with the detector and door conditions. For example, in noncombustible construction with a corridor longer than 15 m, a direct exterior balcony from every dwelling opening onto the dead-end portion can satisfy the alternative to sprinklers under art. 64.29. Lean proves that even someone relying on this balcony option must satisfy all three conditions, including the alarm requirement. A worked case with a 15.001 m corridor satisfies the model.

These proofs concern specified exceptions in a building already subject to chapter X.1. Arts. 3–6.1 determine scope, including the exemption from chapter VIII of Québec’s Safety Code. The model assumes the director has not applied different measures under art. 18.1 and uses whole millimetres and leaves other routes to compliance, independent fire rules and enforcement outside its conclusions. The [fire-safety predicates and proofs](../MontrealLaw/HousingFire.lean) are a hand transcription of pp. 20, 22–24. The [generated article inventory](../MontrealLaw/Articles.lean) separately verifies the three reference pairs.

## What was counted

The [article inventory](../data/articles.csv) contains **149 unique numbered headings**, including inserted numbers such as 25.0.1 and eight headings marked repealed (64.43 through 64.50). The [internal reference table](../data/articles-references.csv) has **74 destination occurrences** across **72 distinct ordered source–target pairs**. This total expands three inclusive ranges in printed order and counts five previous-, next- or current-article references. Repeated mentions are retained. For example, art. 25.0.1 points to art. 64.61 on two different pages. The [five external citation groups](../data/articles-external.csv) in numbered provisions are separated, including the citation of Québec’s Civil Code in art. 18 and old municipal bylaws in arts. 67 and 69.

The inventory covers every numbered heading in the pinned PDF. The [independent pypdf check](../tools/check_housing_headings.py) extracts the heading sequence and PDF page numbers and compares them with the published inventory. The reference audit covers explicit article-level wording inside numbered provisions. It omits chapter-only references, individual answers about cited subparagraphs, implied relationships, references to whole instruments, the two enabling-law citations in the preamble and amendment-history credits. For example, art. 5.1 lists selected paragraphs of art. 25, so the recorded destination is 25 and the edge does not assert that all of art. 25 applies. The PDF ends with an amendment history, without a separate annex of numbered articles. The [machine-readable findings](../results/articles.json) and [Lean file](../MontrealLaw/Articles.lean) report what follows from these extracted records. Lean does not certify the PDF extraction or decide legal effect.

## Reproduce the audit

Download the dated French consolidation from the city record. Its SHA-256 is `77534d18ceb6d4fa7cbc37b47872e475a72c88187b29948c6f88e7118cba30a2`. If the registry replaces the file, the extractor stops on different bytes. The repository includes the derived findings and page numbers only.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install PyMuPDF==1.26.5
python tools/articles.py /path/to/03-096.pdf
lake env lean MontrealLaw/Articles.lean
```

For a second extraction of heading numbers and PDF pages, run the following commands in the same environment.

```sh
python -m pip install pypdf==6.7.1
python tools/check_housing_headings.py /path/to/03-096.pdf
```

The main Python extractor checks byte-for-byte agreement with the five generated files. Use `--write` to regenerate them. The Lean checks cover unique headings, inventory counts, absent destinations and the exact list of references to repealed articles.
