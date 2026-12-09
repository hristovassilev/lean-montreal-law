# Where the two Charter editions send readers

**Schedule C, section 267 gives the same $800,000 annual cap in both editions, but different chapter numbers.** The provision addresses registration fees on Montréal’s own road vehicles used for municipal purposes. The [French Charter](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) prints C-24.1 and encodes that chapter in the link for the Highway Safety Code. The [English Charter EPUB](https://www.legisquebec.gouv.qc.ca/en/epub/cs/C-11.4.epub) prints C-24.2 and encodes that chapter in the link. [Section 674 of C-24.2](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-24.2) describes the replacement of provisions of C-24.1 by the newer code, subject to orders. The discrepancy is visible in the source text itself. The audit does not establish what a court would conclude about the exemption.

## What was checked

The [French EPUB](https://www.legisquebec.gouv.qc.ca/fr/epub/cs/C-11.4.epub) contains 219 chapter hyperlinks and the [English EPUB](https://www.legisquebec.gouv.qc.ca/en/epub/cs/C-11.4.epub) contains 223. We checked every XHTML file in both downloads. Every tagged anchor with an href names a Québec statutory chapter. All 442 hrefs begin with `www.legisquebec.gouv.qc.ca/` and omit a URL scheme. The recorded target is the chapter identifier in that string. The visible citation agrees with the encoded chapter in every case after normalizing the hyphen. Reader software may handle those relative references differently. The EPUB contents menu lives outside the XHTML body files. Anchors without a destination, layout IDs, image and stylesheet paths, and package navigation are excluded.

| Part of Charter | French links | English links |
|---|---:|---:|
| Main body | 105 | 105 |
| Schedule C | 112 | 117 |
| Repeal notices at the end | 2 | 1 |

A link occurrence matches when its source part, source provision and target chapter all agree. Within a provision, the comparison ignores order and retains multiplicity. All 105 main-body occurrences match by this test. Of the 219 French occurrences, 217 have an English match. The [Lean proofs](../MontrealLaw/CharterLinks.lean) characterize exactly what is left in each direction.

| Where | French occurrence left over | English occurrence left over |
|---|---|---|
| Schedule C, s. 55 | — | P-29 |
| Schedule C, s. 114 | — | C-19 |
| Schedule C, ss. 164 and 167 | — | A-19.1 once in each section |
| Schedule C, s. 222 | — | C-47.1 |
| Schedule C, s. 267 | C-24.1 | C-24.2 |
| Repeal notices | R-3 | — |

In ss. 55, 114, 164, 167 and 222, **both editions already cite the chapter shown**. The English edition links to that chapter one extra time in each provision. Differences in linking or repetition cannot by themselves show that a legal duty differs. No claim is made about untagged references, corresponding provisions inside the cited Acts, or whether each external destination remains online.

## Inspect or reproduce the result

The [complete occurrence list](../data/charter-links.csv) records the original address and displayed link label. [The summary](../results/charter-links.json) records source hashes, scope counts and exact unmatched occurrences. Inputs are the Québec publisher's EPUBs, downloaded December 8, 2026. To reproduce, download the official French and English EPUBs linked above to `fr.epub` and `en.epub` and run:

```sh
python3 tools/charter-links.py fr.epub en.epub --check
lake build
```

The extractor reads section IDs in the main body. In Schedule C it finds the number printed at the start of each section and carries it across that section's paragraphs. Repeal notices are grouped separately. Python performs this transcription and records the exact source addresses. Lean checks the resulting edge lists by cancelling matching occurrences one at a time. The full corpus of Québec statutes is outside the project, so target chapter identifiers are compared between editions without a claim of catalogue-wide resolution.
