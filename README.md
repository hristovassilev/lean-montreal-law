# Montréal by-laws: a catalogue audit and selected rules in Lean

[![Verify](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml/badge.svg)](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml)

[Français](README.fr.md) · [What is formalized](notes/proof-coverage.md) · [Findings and source notes](notes/) · [Download the catalogue](data/catalogue.csv) · [Reproduce the checks](#reproduce-the-checks)

The municipal export contains **29,962 records and 35,122 links**. Python extracts and checks those records. Lean independently checks properties of the resulting inventory. A separate set of Lean models translates **selected provisions** on traffic, heating, fire safety, trees, water use, petitions, council votes, idling and animal identification or care into rules about people, actions, measurements and outcomes. **This project has established no contradiction between binding legal obligations.**

| Finding | How to read the evidence |
| --- | --- |
| Three housing provisions cite repealed article 64.45. | The inventory identifies three citations to a printed repeal marker. The 2012 enactment confirms the repeal. A separate rule model shows why the alarm condition in the corridor exception still matters. [Source and proofs](notes/articles.md) |
| A private tree at exactly 8 cm at chest height and 9 cm at the stump falls outside the borough guide’s size bullet. | In the non-ash case at the specified heights, the two bylaws agree that these measurements meet the certificate threshold. Lean characterizes every boundary case the guide omits. [Rule, guide and proof](notes/sud-ouest-tree-permits.md) |
| A vacant building can be subject to both a 10°C floor and a 15°C floor. | For a wholly vacant residential building in the scope of both provisions, a working permanent system capable of 21°C and maintaining 15°C throughout supplies a witness satisfying both. Maintaining 12°C meets only the lower floor. [Rules and proof](notes/housing.md) |

The review used AI assistance to identify and model candidate findings. The evidence for each is its dated source, the translation into a predicate where supplied, and the proposition that Lean checks. The [proof coverage table](notes/proof-coverage.md) lists the legal question and unproved assumptions for each model. The catalogue work adapts [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law) to Montréal’s publications.

## Which fine would apply to a motorcycle on a cycle path?

Consider an ordinary private rider on a gasoline motorcycle on a cycle path governed by Mercier–Hochelaga-Maisonneuve’s April 2023 edition of C-4.1. Article 24 excludes that use. For a first offence, article 78(2°) gives **$100–$200** and article 89 gives **$30–$50**. If one fine must satisfy both, no amount works. If one schedule governs, **$100** fits article 78 and **$30** fits article 89. On a first repeat, **$100** satisfies both. The project leaves the choice of governing clause open. [Borough text, pp. 9, 22–23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22) · [Printed amounts](results/traffic-tariffs.csv) · [Lean definitions and proofs](MontrealLaw/TrafficPenaltyConflict.lean)

Several public guides can be corrected without changing a bylaw. Montréal’s idling page gives a gasoline car **three minutes** and omits Outremont’s **ten-second** rule. A tenant guide can make an unused room in an occupied dwelling sound eligible for the lower heating threshold. Le Sud-Ouest’s tree-permit guide omits equality in its size bullet. The petition page gives borough by-elections a much longer filing blackout than the bylaw.

**[Read the cases, sources and proposed fixes](notes/conflicts-and-simplifications.md)**, including French wording for the resident guides and two possible amendments for the competing fines.

## What we found

### 1. Three housing provisions point to the same repealed article

Articles **64.11(3°), 64.22(1°) and 64.28(1°)** of bylaw 03-096 still refer to **64.45** in the [September 2026 consolidation](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96). The [original 2012 fire-prevention bylaw, art. 10, PDF p. 3](https://montreal.ca/reglements-municipaux/recherche/60d7d01efd65318b1959d2be), expressly repealed it. All **74** internal reference occurrences we extracted resolve to a printed heading. Checking whether each heading still has operative text reveals the three stale citations. Article 64.28 also states an alarm requirement in its own words. The finding does **not** establish an exemption from any safety obligation. [Source pages, history and proof](notes/articles.md)

### 2. The French and English charters cite different Highway Safety Codes

Schedule C, section 267 exempts the City from up to **$800,000 a year** in registration fees on its own vehicles used for municipal purposes. The [French edition](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) prints and links to chapter **C-24.1**. The [English edition](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4?langCont=en) prints and links to **C-24.2**. Québec's [official notice for C-24.1](https://www.legisquebec.gouv.qc.ca/fr/pdf/cs/C-24.1.pdf#page=1) explains that the newer code replaced it, subject to exceptions. The cap agrees in both languages. The disagreement is the chapter cited. [Side-by-side audit of all 442 chapter links](notes/charter-links.md)

### 3. A skating penalty still points to a paragraph about pedestrians

In the **February 2, 2001 consolidation** of traffic bylaw C-4.1, article 76 points skaters to article 24, paragraph 2, which told them to follow bicycle rules. In [Mercier–Hochelaga-Maisonneuve’s April 2023 edition, pp. 9–10 and 21](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55), the penalty still points there. But the paragraph now allows pedestrians to walk on a multipurpose path. The rule about skaters moved to **24.1**. The same edition also sends a reserved-parking provision to a subparagraph marked repealed. Neither finding establishes that a particular ticket can be overturned. [The two editions and page-by-page audit](notes/traffic.md)

### 4. Is 5,000 the minimum for an Anjou petition?

The [City guide](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative) lists **5,000 signatures** for an Anjou borough consultation. [Bylaw 05-056, Annex B, art. 15](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=90) uses **5% of residents aged 15 or older**, capped at 5,000. Québec's [2026 population decree](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/gazette/pdf_encrypte/lois_reglements/2025F/86980.pdf#page=25) puts Anjou at **45,817 residents of all ages**. Even counting every child and rounding up gives only **2,291**. The bylaw uses a municipal census profile, and the clerk's public notice supplies the figure for an actual petition. Five thousand eligible signatures can satisfy both figures. The question is how many are necessary. **2,291 is an upper-bound illustration** under the assumed population bound. [Sources and proof](notes/initiative.md)

### 5. A start date in 2099 is a publishing workaround

The catalogue says a [co-operative housing subsidy bylaw](https://montreal.ca/reglements-municipaux/recherche/615b392fee486000110b28d5) adopted in 2021 takes effect on **December 31, 2099**. The City's own record identifies this as a fictitious date used to publish the entry online. The [clerk’s 2021 notice](https://applicatif.ville.montreal.qc.ca/som-fr/pdf_avis/pdfav31988.pdf#page=2) says an executive committee order sets the effective date. A date filter applied to the CSV alone would miss the explanation. [Evidence and five more catalogue examples](notes/catalogue-examples.md)

### 6. One missing record accounts for a third of all unmatched links

Of **35,122** declared links, **130** lead to **28** IDs absent from the export. **43 of those 130** point to the same ID, all from L’Île-Bizard–Sainte-Geneviève. In one traceable example, the borough's zoning amendment links both to the missing ID and to the correct, present base bylaw. The records alone do not establish what the other ID was meant to identify. [Inspect all exceptions](results/catalogue-exceptions.csv) · [Worked example](notes/catalogue.md)

The catalogue has **315** links where the target’s recorded adoption date is later than the source’s. **282** remain after setting aside pairs that touch any of 16 records with adoption years before 1800. One zoning amendment entered as year **0202** accounts for **29** of the excluded 33. The borough minutes establish the actual year as **2020**. Other dates were left as published. One 2009 LaSalle zoning amendment points to a consolidation dated 2026. Treating every link as a later law changing an earlier one would produce a false history. [Full graph and date analysis](notes/chronology.md)

### 7. One left turn helps explain 1,003 links to one traffic bylaw

The most frequently linked instrument is **C-4.1**, Montréal's traffic and parking bylaw. It receives links from **887 orders and 116 bylaws**. One order concerns a single left turn in Côte-des-Neiges–Notre-Dame-de-Grâce. Reading the 1,003 links as 1,003 rewrites of the bylaw would exaggerate what the data says. [Examples and IDs](notes/catalogue-examples.md)

### 8. A 43–0 council vote can fall one vote short

With all 65 council offices filled, the City needs **33 yes votes** to exercise a power assigned to all borough councils for exactly two years. Extending that declaration by one month raises the threshold to **44**. A vote of 43 in favour, none against and 22 not voting would fall short. The same tally clears the voting threshold for amending Montréal's municipal rights charter, which counts votes cast. [Charter provisions, a real council decision and proofs](notes/governance.md)

## What is covered?

| Source | Coverage and result |
| --- | --- |
| [City catalogue](notes/catalogue.md), December 7, 2026 export | All **29,962 records** in the snapshot: **24,950 bylaws, 4,773 orders and 239 resolutions**. All **35,122** entries in the `modifiedBylaws` field were checked against the record IDs. **34,992** resolved, **130** did not, and **4** records link to themselves. |
| [Housing bylaw 03-096](notes/articles.md), September 1, 2026 consolidation | Every numbered heading in the document: **149**, including **8** marked repealed. The audit distinguishes an absent heading from a printed heading whose rule has been repealed. |
| [Québec’s Montréal charter, both languages](notes/charter.md), October 15, 2026 consolidation | **695 numbered provisions per edition** (349 in the main Act and 346 in Schedule C). All section numbers match in sequence, but **215 numbers** occur in both parts. Schedule C §§220.2–220.4 are marked *replaced* in French and *repealed* in English. The enacted amendment replaced four sections with one. |
| [Charter cross-references](notes/charter-links.md) | **219 French and 223 English** tagged statutory chapter references. Every one of the **105** links in the main body of each edition matches by location and target. The differences occur in Schedule C and the repeal notices. |
| [Traffic and parking bylaw C-4.1](notes/traffic.md) | **89** numbered articles in the February 2001 consolidation and **96** in the 2023 Mercier–Hochelaga-Maisonneuve edition. **176** extracted internal target occurrences across the two editions. Borough boundaries and dates matter. |
| [Heating in dwellings](notes/housing.md) | At exactly **−23°C** outside, art. 37 still requires a system capable of maintaining **21°C** in each habitable room. A living room at 22°C cannot offset a bedroom that can reach only 20°C. |
| [Potable-water bylaw 13-023](notes/bylaw-inventory.md) | **32** article headings and **8** internal article destinations. Its repeal clause names **9** older municipal instruments, while the catalogue gives the bylaw just **1** outgoing link. |
| [Water use](notes/water.md) | Odd-numbered addresses can meet the portable-sprinkler schedule on **July 31 and August 1**, two successive evenings. The notes explain the weather, time, runoff and public-notice conditions. |
| [Petitions](notes/initiative.md) and [council votes](notes/governance.md) | Models distinguish signature collection from a final decision, and votes cast from the full council membership. |

The [city’s data description](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux) expressly limits the export to records published on its site. It contains no article text or definitive in-force field. This release does not check every article in all 29,962 records, every rule applicable in Montréal, or legal equivalence between languages. The city, its boroughs, the agglomeration and Québec are distinct authorities.

## Explore a record

The lookup tool searches titles in French or English, filters by territory and follows links in either direction. It works offline with the frozen data. The title search for 1488 in Verdun returns eight records, including amendments. The next command opens the pension bylaw itself by its unique ID. The final example lists the first three of the 43 sources pointing to one absent target.

```sh
python3 tools/lookup.py --search 1488 --territory Verdun
python3 tools/lookup.py --id 60d7d18efd6531815c59d980 --limit 2
python3 tools/lookup.py --id 60d7ee30fd6531d8a35a5841 --limit 3
```

## Reproduce the checks

Install the version in [`lean-toolchain`](lean-toolchain) with [elan](https://github.com/leanprover/elan), then run these commands from the repository root.

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
python3 tools/catalogue.py --check
python3 tools/chronology.py --check
lake build
lake env lean -DwarningAsError=true tools/CheckAxioms.lean
lake env python3 tools/check_public_axioms.py .lake/build/lib/lean
```

The Python commands also rebuild five subject modules from their committed CSV inventories and compare the generated files byte for byte. The [source manifest and recovery instructions](notes/source-preservation.md) identify the six original PDFs and EPUBs needed to repeat the extraction, plus thirteen supporting documents. The Lean build checks the generated catalogue, the article inventories and the hand-written rule models. No Mathlib download is needed. For a low-memory build with an existing Lean binary, run `sh tools/check-lean.sh` to check one file at a time. See the [catalogue method](notes/catalogue.md) and the [individual source notes](notes/) for the input hashes and commands that reproduce each legal-text audit. The catalogue uses ordinary kernel-checked proofs. Its combined `summary_checked` theorem depends on no axioms. CI asks Lean for the transitive axiom dependencies of every public declaration listed in the project modules’ compiler indexes. Only standard Lean foundations are accepted. A custom axiom or an admitted proof used by a public result fails this check.

**What remains a matter of interpretation?** Python can reproduce the catalogue counts and lookup results. The Lean rule models also prove statements for every input in a declared domain, such as every rational pair of tree diameters or every fine in whole cents. Those proofs start from the encoded rules. Matching the French text, identifying the controlling enactment and establishing the facts of a real case require separate review. A source hash identifies an edition. A passing build does not certify legal currency or citywide coverage.

[Original code under MIT](LICENSE) · [Ville de Montréal catalogue under CC BY 4.0, source credits and reuse](NOTICE.md)
