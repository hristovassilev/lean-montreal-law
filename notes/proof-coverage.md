# Which parts of Montréal law are formalized?

The December 2026 repository has a complete audit of the records in one municipal catalogue export and nine hand-written Lean modules for particular legal questions. The export has no article text. It cannot serve as a semantic representation of the 24,950 bylaws, 4,773 orders and 239 resolutions it indexes. The project has established no contradiction between binding legal obligations.

## Legal rules

Each link below identifies the dated source, operative clauses and assumptions. A case can be outside a model even when the surrounding law applies.

| Subject | Question Lean answers | What must come from outside the proof |
| --- | --- | --- |
| [Traffic fines](traffic.md) | Given the path, traveller, any relevant breach of the incorporated bicycle rules and offence stage, which whole-cent amounts satisfy all triggered branches of arts. 76(2°), 78(2°) and 89? The evaluator also distinguishes an empty intersection from a trip triggering no branch. | Correct road and vehicle classification, applicable exemptions, breach of the incorporated Code, offence history and legal priority between schedules. The skater limb of art. 76(2°) has a separate textual audit. |
| [Tree felling in Le Sud-Ouest](sud-ouest-tree-permits.md) | Does the operation count as felling under art. 397? Do the diameters bring it within art. 397.1? Do the facts meet one of the six express grounds, and does item 5 require replacement? A separate proof identifies exactly which measurements the guide's size bullet misses. | Measurements, the facts supporting each ground and expert conclusions. The model returns an interpretation question when a shoreline opening of a different width could be decisive. The borough issues the certificate. |
| [Idling in Outremont](outremont-idling.md) | For a specified hour and fixed circumstances, does the measured duration exceed art. 32 after applying all eleven exceptions in art. 33 and the art. 34 temperature source? The evaluator agrees with a separately written clause-by-clause specification. | Vehicle use, the hourly airport observation and measured stationary engine time. Changing circumstances during an hour require additional assessment. |
| [Portable lawn watering](water.md) | Does the use pass the selected rules on equipment, time, rain, date/address parity, new planting, runoff and public notices? The evaluator distinguishes an out-of-scope use and can compare alternative readings of art. 11. | Actual weather, property address, work and notice facts. The chosen day-count and exact closing-time conventions are visible inputs. |
| [Heating](housing.md) | Can one room offset a shortfall in another? When can the vacant-building 10°C and vacant-dwelling 15°C rules both be satisfied? | The room and building classifications, system condition, temperature history and any alternative measures. The 10/15 comparison assumes spatially uniform temperatures in a wholly vacant residential building. |
| [Housing fire safety](articles.md) | What follows if an alarm system exists despite the citation to repealed art. 64.45? Which express conditions survive the stair and dead-end corridor exceptions? | Chapter X.1 applicability, building facts and approved alternatives. The audit does not establish the consequences of the repeal for every building. |
| [Petitions](initiative.md) | Who meets the selected signer, number and medium conditions? When can the bylaw and guide disagree about a repeat project or an election-period filing? | The territory and elections that affect a particular process, exact notice dates, eligible signatures, the census profile and the clerk’s notice. The model does not adjudicate a petition. |
| [Council voting](governance.md) | Given a tally and the resulting duration, does the motion satisfy the specified majority? When can the two-thirds-of-members and two-thirds-of-votes-cast tests yield different results? | A valid sitting and an eligible motion of the specified type. The two provincial charter provisions govern different motions. |
| [Animals](animal-guidance.md) | When does a chip excuse a licensed cat’s tag, how does that compare with two City pages, and what satisfies the rabbit’s initial 15-day sterilization or veterinary-document condition? | Actual chip/permit linkage, a valid prescribed veterinary opinion and the applicable trigger date. The notice procedure for a potentially dangerous dog remains a textual comparison. |

## Inventories and source checks

| Material | What the repository checks |
| --- | --- |
| [Catalogue](catalogue.md), [exceptions and chronology](chronology.md) | The CSV importer checks the recorded links and their order and generates the Lean catalogue. The kernel checks the aggregate inventory. Python produces the chronology, including the distinction between raw dates and screened pairs. Unmatched IDs concern this export. |
| [Housing headings and references](articles.md) | Printed headings, repeated and ranged references, and repeal markers in one pinned consolidation. An independent PDF reader checks all 149 headings and page numbers. |
| [Traffic texts](traffic.md) | Article and qualified paragraph references in two pinned editions. Five numeric tariff ranges are extracted from their actual clauses before Lean compares them. The legal meanings of the referenced paragraphs require reading their text. |
| [Water inventory](bylaw-inventory.md) | Headings, article targets and the repeal clause in the dated water bylaw. The catalogue relationship field is a different source. |
| [City Charter sections](charter.md) and [chapter citations](charter-links.md) | Section designations and markers in each EPUB, and all 442 tagged chapter citations across both editions. Equal identifiers or chapter labels do not establish equivalent legal effects. |
| [Other source comparisons](conflicts-and-simplifications.md) | The guide wording, drafting history, recorded dates, and individual observations beyond the rule table are documented against their sources. A textual finding is not a Lean theorem unless a named model establishes it. |

## Reproducing and interpreting the result

The [build commands](../README.md#reproduce-the-checks) check the imported modules, catalogue, generated subject files and tests. The [source instructions](source-preservation.md) distinguish committed inventories, the original PDF/EPUB inputs, and web guidance whose wording may change. [Traffic](traffic.md) and [watering](water.md) include runnable examples.

On the December 9, 2026 review, the four original municipal PDF extractions, both Charter EPUB extractions, the supplementary housing heading check and the hashes of all 19 archived sources reproduced. Deliberately dropping an upper fine bound, removing the walking exception, changing the tree's distance comparator, ignoring the end of a watering notice or treating an unlinked chip as sufficient each broke a corresponding result. These tests detect specific translation errors. Agreement with the enacted French text and later amendments remains a separate, provision-by-provision question.
