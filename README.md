# Montréal law in Lean 4

[Français](README.fr.md) · [Findings and source notes](notes/) · [Download the catalogue](data/catalogue.csv) · [Reproduce the checks](#reproduce-the-checks)

Three fire-safety provisions in Montréal's housing bylaw still cite a rule repealed in 2012. The number survives on the page, so a program that checks only whether the number exists would miss all three.

This project audits **every record in Montréal’s published bylaw catalogue** and examines selected legal texts article by article. It adapts the method of [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law) to the sources Montréal actually publishes. The catalogue records amendments and related instruments. For citations inside bylaws, we go back to the texts.

## What we found

### 1. Three housing provisions point to the same repealed article

Articles **64.11(3°), 64.22(1°) and 64.28(1°)** of bylaw 03-096 still refer to **64.45** in the [September 2026 consolidation](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96). The [2012 fire-prevention bylaw, art. 10](https://ville.montreal.qc.ca/pls/portal/docs/PAGE/ARROND_CDN_EN/MEDIA/DOCUMENTS/REGLEMENT_SUR_LA_PREVENTION_DES_INCENDIES_12-005.PDF#page=3), expressly repealed it. All **74** internal reference occurrences we extracted resolve to a printed heading. Checking whether each heading still has operative text reveals the three stale citations. Article 64.28 also states an alarm requirement in its own words. The finding does **not** establish an exemption from any safety obligation. [Source pages, history and proof](notes/articles.md)

### 2. The City's petition guide gives Anjou a figure its population cannot explain

The [City guide](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative) lists **5,000 signatures** for an Anjou borough consultation. [Bylaw 05-056, Annex B, art. 15](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=90) uses **5% of residents aged 15 or older**, capped at 5,000. Québec's [2026 population decree](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/gazette/pdf_encrypte/lois_reglements/2025F/86980.pdf#page=25) puts Anjou at **45,817 residents of all ages**. Even counting every child and rounding up gives only **2,291**. The bylaw uses a municipal census profile, and the clerk's public notice supplies the figure for an actual petition. The discrepancy deserves an explanation. **2,291 is a cross-check, not a filing threshold.** [Sources and proof](notes/initiative.md)

### 3. A start date in 2099 is a publishing workaround

The catalogue says a [co-operative housing subsidy bylaw](https://montreal.ca/reglements-municipaux/recherche/615b392fee486000110b28d5) adopted in 2021 takes effect on **December 31, 2099**. The City's own record identifies this as a fictitious date used to publish the entry online. The [clerk’s 2021 notice](https://applicatif.ville.montreal.qc.ca/som-fr/pdf_avis/pdfav31988.pdf#page=2) says an executive committee order sets the effective date. A date filter applied to the CSV alone would miss the explanation. [Evidence and four more catalogue examples](notes/catalogue-examples.md)

### 4. One missing record accounts for a third of all unmatched links

Of **35,122** declared links, **130** lead to **28** IDs absent from the export. **43 of those 130** point to the same ID, all from L’Île-Bizard–Sainte-Geneviève. In one traceable example, the borough's zoning amendment links both to the missing ID and to the correct, present base bylaw. The records alone do not establish what the other ID was meant to identify. [Inspect all exceptions](results/catalogue-exceptions.csv) · [Worked example](notes/catalogue.md)

### 5. One left turn helps explain 1,003 links to one traffic bylaw

The most frequently linked instrument is **C-4.1**, Montréal's traffic and parking bylaw. It receives links from **887 orders and 116 bylaws**. One order concerns a single left turn in Côte-des-Neiges–Notre-Dame-de-Grâce. Reading the 1,003 links as 1,003 rewrites of the bylaw would exaggerate what the data says. [Examples and IDs](notes/catalogue-examples.md)

### 6. A 43–0 council vote can fall one vote short

With all 65 council offices filled, the City needs **33 yes votes** to exercise a power assigned to all borough councils for exactly two years. Extending that declaration by one month raises the threshold to **44**. A vote of 43 in favour, none against and 22 not voting would fall short. The same tally clears the voting threshold for amending Montréal's municipal rights charter, which counts votes cast. [Charter provisions, a real council decision and proofs](notes/governance.md)

## What is covered?

| Source | Coverage and result |
| --- | --- |
| [City catalogue](notes/catalogue.md), December 7, 2026 export | All **29,962 records** in the snapshot: **24,950 bylaws, 4,773 orders and 239 resolutions**. All **35,122** entries in the `modifiedBylaws` field were checked against the record IDs. **34,992** resolved, **130** did not, and **4** records link to themselves. |
| [Housing bylaw 03-096](notes/articles.md), September 1, 2026 consolidation | Every numbered heading in the document: **149**, including **8** marked repealed. The audit distinguishes an absent heading from a printed heading whose rule has been repealed. |
| [Selected municipal rules](notes/) | Source-linked models state their assumptions, legal exceptions and the exact question each theorem answers. |

The [city’s data description](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux) expressly limits the export to records published on its site. It contains no article text or definitive in-force field. This release does not check every article in all 29,962 records, every rule applicable in Montréal, or legal equivalence between languages. The city, its boroughs, the agglomeration and Québec are distinct authorities.

## Reproduce the checks

Install the version in [`lean-toolchain`](lean-toolchain) with [elan](https://github.com/leanprover/elan), then run these commands from the repository root.

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
python3 tools/catalogue.py --check
lake build
```

The first two commands test the importer and regenerate the catalogue results in memory for a byte-for-byte comparison. The Lean build checks the generated catalogue, the article inventories and the hand-written rule models. No Mathlib download is needed. See the [catalogue method](notes/catalogue.md) and the [housing PDF instructions](notes/articles.md) for source hashes and extraction details. The catalogue uses ordinary kernel-checked proofs. Its combined `summary_checked` theorem depends on no axioms.

**What a proof establishes.** Lean can establish that an ID is absent from the supplied records, that an article in the supplied inventory is marked repealed, or that a threshold follows from a stated rule. A person still has to check the source edition, interpret the words and decide what applies to a real case. This is an independent research repository, not an official legal consolidation.

[Original code under MIT](LICENSE) · [Ville de Montréal catalogue under CC BY 4.0, source credits and reuse](NOTICE.md)
