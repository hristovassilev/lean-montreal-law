# Which section of Montréal’s Charter?

Québec’s official French and English EPUB editions of the *Charter of Ville de Montréal, metropolis of Québec*, C-11.4, updated October 15, 2026, contain **695 numbered section headings in each language**. Each heading occurs at the same position and within the same part in both editions. This includes editorial placeholders where a section once stood.

**215 bare section numbers appear twice.** Section 1 of the main Act constitutes the City. Section 1 of Schedule C authorizes certain agreements for managing City property, programs and services. A search index keyed on the chapter and bare number would give both the same identity. Of the 695 numbered positions, just 480 are distinct if you strip away the schedule name.

| Part in publication order | Numbered section headings per language |
| --- | ---: |
| Main Act, Chapters I through VII | 15 + 143 + 80 + 53 + 1 + 41 + 16 = **349** |
| Schedule C | **346** |
| Preamble, Schedules A, B, D and E, and the repeal notices | 0 |

The remaining schedules contain descriptions, lists and other material. Zero means the publisher did not designate numbered **sections** there. The inventory does not count chapters, borough names, numbered paragraphs, or subparagraphs as if they were sections.

## Where the published wording differs

In **Schedule C, sections 220.2, 220.3 and 220.4**, French gives the standalone notice *Remplacé* (“replaced”). English gives *Repealed*. These are the only three differences when all 695 positions are classified by their opening notice as “repealed,” “replaced,” or neither. The proof does not compare the rest of the wording for equivalence.

The enacted amendment explains the apparent discrepancy. [Section 108 of SQ 2023, chapter 12, p. 37](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/Fichiers_client/lois_et_reglements/LoisAnnuelles/fr/2023/2023C12A.PDF#page=37) replaced four former sections, 220.1 to 220.4, with a single new section numbered 220.1. The three former numbers no longer contain operative text in either edition. A statutory-history index that relies on the English placeholders alone would miss that the legislation replaced the four as a group.

## Inspect or reproduce the results

- [French official text](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) and [French EPUB](https://www.legisquebec.gouv.qc.ca/fr/epub/cs/C-11.4.epub)
- [English official text](https://www.legisquebec.gouv.qc.ca/en/document/cs/C-11.4) and [English EPUB](https://www.legisquebec.gouv.qc.ca/en/epub/cs/C-11.4.epub)
- [Section inventory in both languages](../data/charter-sections.csv), [counts and source hashes](../results/charter-sections.json), [Lean proofs](../MontrealLaw/Charter.lean), and [the separate comparison of linked citations](charter-links.md)

Download the two official EPUBs and run the following commands from the repository root.

```sh
python3 tools/charter.py fr.epub en.epub --check
lake build
```

The Python extractor checks the list of content parts against the EPUB reading order, excluding the cover. Within each main-body chapter it reads the printed section labels and compares the entire sequence with the tagged section containers. A tagged section missing its typographic label therefore fails the check. It also checks the order of entries present in the main-body navigation index. Schedule C prints its numbers without individually tagged section containers. There the extractor reads the publisher’s typographic designation. It checks for duplicates within each scope. The resulting dataset contains section numbers and status classifications only.

Both inputs are pinned by SHA-256. If the publisher updates its live download, compare the new edition before updating the hashes or the stated date. Lean independently checks equality of the two lists of main and Schedule C designations, their sizes, and the exact set of disagreements between the two status classifications. The translator’s choices, legal effect of other provisions, and unmarked historical changes are outside these checks.
