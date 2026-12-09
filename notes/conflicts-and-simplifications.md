# Montréal’s cycle-path fines and six resident guides

The April 2023 Mercier–Hochelaga-Maisonneuve traffic consolidation prints two penalty schedules for certain cycle-path offences. For three of the six comparisons below, no single amount fits both schedules. Whether the same fine must satisfy both schedules is a legal question the sources reviewed here leave open. The other cases concern the wording of public guides. Source editions and dates are given in each case.

## One motorcycle ride, two fine ranges

Consider a first-time offender riding an ordinary gasoline motorcycle on a bicycle path in Mercier–Hochelaga-Maisonneuve. Assume a path governed by the borough bylaw, an ordinary private rider and no exemption. In the borough’s April 2023 consolidation of C-4.1, [article 24, first paragraph, p. 9](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9) restricts use of the cycling network to listed users. The rider falls outside that list. Two penalty clauses refer to this breach. The last column tests a single fine against both printed ranges.

| Offence history | [Article 78(2°), p. 22](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22), nonpedestrian violating art. 24, first paragraph | [Article 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23), anyone violating art. 24 or 24.1 | Amount allowed by both |
| --- | --- | --- | --- |
| First offence | $100–$200 | $30–$50 | None |
| First repeat | $100–$200 | $50–$100 | Exactly $100 |
| Subsequent repeat | $100–$200 | $100–$200 | $100–$200 |

### A pedestrian on a bicycle-only path

Consider a pedestrian walking along the same borough’s bicycle-only track, with no applicable exception. [Article 24, second paragraph, p. 9](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9) expressly permits walking on a multipurpose path. Walking there is outside this example. For a pedestrian who does breach the first paragraph, [article 76(2°), p. 21](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=21) gives a single range of $15–$30. It prints no separate rate for a repeat offence. Article 89 covers anyone who breaches article 24.

| Offence history | Article 76(2°) | Article 89 | Amount allowed by both |
| --- | --- | --- | --- |
| First offence | $15–$30 | $30–$50 | Exactly $30 |
| First repeat | $15–$30 | $50–$100 | None |
| Subsequent repeat | $15–$30 | $100–$200 | None |

**How it happened.** In 2013, [borough bylaw C-4.1-7, arts. 3–5](https://montreal.ca/reglements-municipaux/recherche/60d7d63ffd6531c24959f02b) replaced article 24, inserted article 24.1 and added the new penalty in 89. The April 2023 consolidation also retains the older 78(2°). Readers looking under traffic offences can easily miss article 89, which appears under a heading about towing offences.

**What the intersection establishes.** On a first motorcycle offence, $100 satisfies article 78 and $30 satisfies article 89. The ranges are each usable on their own. The empty intersection would matter if a court had to impose one fine satisfying *both* clauses. Neither the text comparison nor the proof establishes that legal premise. A rider can also comply with the underlying conduct rule.

**Possible drafting changes.** The borough could first check subsequent amendments, decisions and charging practice. If it wants the same graduated fine for everyone under articles 24 and 24.1, it could keep article 89, move it under traffic offences and remove the competing references in 76(2°) and 78(2°). If it wants different rates by road user, it could retain the pedestrian and nonpedestrian rates for article 24, first paragraph, limit article 89 to article 24.1 and remove the obsolete skating reference in 76(2°). Both approaches preserve the permission to walk on multipurpose paths. A change should identify which tariff governs each covered offence.

The [Lean model](../MontrealLaw/TrafficPenaltyConflict.lean) encodes the listed users and path types, the pedestrian exception and the printed ranges. It checks the intersections in both tables in cents. Reading the dated French text supplies those definitions. Enforcement and legal priority remain open. The borough describes the consolidation as a reading aid. The [earlier traffic audit](traffic.md) also traces the enacted amendments and the separate skating reference. This result is specific to this borough and edition.

## What the City can simplify in its public guidance

| Where the question arises | A case where the wording matters | First change to make |
| --- | --- | --- |
| [Idling in Outremont](outremont-idling.md) | At 15°C, idling an ordinary parked gasoline car for 60 seconds is within the city guide’s three minutes and exceeds the borough’s ten seconds per hour. | Put the borough beside the general limit in both languages. State the occupancy and weather conditions for the three-minute exception. |
| [Petitioning for a borough consultation](petition-guidance.md) | In a year without a general election, someone reading the city guide in July after a March borough by-election could wait until November to submit. The by-election suspension in Annex B, article 5 ends the day after polling. | Put general elections and by-elections on separate lines. Ask for three representatives and mark one as the contact. |
| [Heating an apartment](housing-guidance.md) | In an occupied apartment at 0°C outdoors, a spare bedroom that can reach only 16°C fails the heating-capacity test. The tenant guide groups vacant rooms with non-habitable spaces. Separately, a vacant duplex at 12°C can pass the building rule and fail the dwelling rule. | Put the object before the number in a single table. Distinguish a vacant building, a vacant dwelling, a non-habitable space and a habitable room in an occupied dwelling. |
| [Removing a private tree in Le Sud-Ouest](sud-ouest-tree-permits.md) | An ordinary non-ash tree exactly 8 cm across at 1.3 m above ground, and 9 cm at stump height, already requires a certificate before felling. The borough’s size bullet says *more than* 8 cm or *more than* 10 cm. | Print both measurement heights and the inclusive thresholds. Give each pruning, root-cutting and fill threshold its own row. They use different comparisons. |
| [Licensing a cat](animal-guidance.md) | The permit page tells residents the cat must always wear its tag. Article 20 expressly exempts a cat whose microchip information allows its permit number to be verified. A chip without that link does not establish the exemption. | Keep the permit obligation and add one sentence explaining exactly when the tag is optional. The same note covers rabbits, written notices and a wrong bylaw number. |
| [Water-cooled equipment and outdoor water use](water-guidance.md) | A corporation that owns an exclusively residential building sees a first-offence range of $200–$500. Article 29 of 13-023 gives $400–$1,000 for a corporation. | Use building type to identify the applicable bylaw, then use the offender’s legal status to select the fine. The same note covers pools, sprinklers and new lawns. |

The guide comparisons come from reading the dated documents. The [proof coverage table](proof-coverage.md) identifies which legal conditions have executable models, including idling, animal tags and election periods. The [tree-size proof](../MontrealLaw/TreePermit.lean) checks the exact boundary of the diameter discrepancy. The [heating proof](housing.md) checks the two temperature floors. The [watering proof](water.md) compares the competing readings of article 11. The claims about what the guides tell residents depend on the passages linked in the notes.

## A practical order of work

1. **Correct advice that can change an immediate decision.** The city web editors and the relevant services can correct the Outremont limit, petition instructions, heating categories, permit thresholds and cat-tag exception against the cited articles. Keep the French and English versions together. An example in each guide lets residents recognize their own case.
2. **Ask the borough which cycle-path tariff it applies.** Put the two ranges and their legislative history side by side. If the borough confirms the overlap remains, it can decide whether an amendment would clarify the schedule. A single schedule can show the conduct, road user and repeat-offence stage. Check that each combination leads to exactly one range and that exceptions still point to the right paragraph.
3. **Prevent the same errors after amendments.** Keep a short record for each public-facing number with the authority, territory, article, comparison sign, unit, measurement point and exceptions. For a tree threshold, test one measurement just below it, one exactly at it and one just above it. For petitions, test both a general election and a by-election. An editor can run these cases whenever the rule or either language page changes.

The first group of changes can explain existing rules without rewriting them. Decisions about the size of fines or about conditions an enacted exception leaves unclear require review by the authority responsible. None of the examples establishes that a resident received an incorrect fine or was refused a service.
