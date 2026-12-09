# Two broken cross-references inside Montréal's traffic bylaw

Mercier–Hochelaga-Maisonneuve’s April 2023 edition of C-4.1 contains two references whose article numbers still exist. One leads to a repealed numbered paragraph. The other leads to a paragraph that changed subject. Both can be traced to enacted borough amendments.

### A parking clause still points to a power repealed in 2014

[Article 30(3°), p. 11](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=11) prohibits parking where signs reserve spaces for other vehicles. It cites paragraphs 5° and 6° of article 3, among other grounds. In the February 2, 2001 consolidation, 3(5°) empowered the executive committee to designate accessible parking spaces.

[Amending bylaw RCA13-27004](https://montreal.ca/reglements-municipaux/recherche/60d7d873fd6531d50b59fa20) took effect on June 10, 2014. Its first two articles repealed 3(5°) and put the accessible-parking power at 4(12°). In the 2023 edition, [3(5°) is marked repealed, p. 4](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=4), and [4(12°) still contains the power, p. 6](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=6). Article 30(3°) kept the old number. Its other references, including 3(6°), remain. There is no basis here for concluding that a reserved space may be used without authorization.

### A skating penalty now points to permission for pedestrians

In the February 2, 2001 consolidation, article 24, second paragraph, required people on roller skates in a cycle lane to follow the bicycle rules. Article 76(2°) specified a penalty for a skater contravening that paragraph. In 2013 the borough [enacted C-4.1-7, arts. 3–5](https://montreal.ca/reglements-municipaux/recherche/60d7d63ffd6531c24959f02b). It replaced article 24, added a bicycle-rules obligation for inline skaters and other named users in 24.1, and introduced a separate penalty in 89. It took effect October 8, 2013.

The April 2023 text preserves the reference in [76(2°), p. 21](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=21). Its destination at [24, second paragraph, p. 9](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9) now permits pedestrians to walk on a multipurpose path. [Article 24.1, p. 10](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=10) contains the skating rule, and [89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) expressly references 24 and 24.1. The mismatch is visible in the old penalty clause. Whether a particular charge is valid is outside this audit.

### Why the edition matters

The [catalogue record for the February 2001 consolidation](https://montreal.ca/reglements-municipaux/recherche/60d7608ffd6531478e577c59) is the most frequently referenced record in the frozen municipal catalogue. Its sole regulatory-text attachment is dated **February 2, 2001**, before the municipal reorganization. Its article 69 sets a $50 towing fee (PDF p. 21, printed p. 18). The [borough's April 2023 edition](https://montreal.ca/reglements-municipaux/recherche/6440340d1bdef81832624b05) marks 61–75 and 88 repealed and cites agglomeration bylaw RCG 19-004. A [Rosemont borough staff report, p. 144](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Rpp/CA_Rpp_ODJ_LPP_ORDI_2022-05-02_19h00_FR.pdf#page=144) independently identifies that replacement. The 2001 fee cannot be read as a current citywide tariff.

### Audit coverage

| Measure | Former Montréal, Feb. 2001 | Mercier–Hochelaga-Maisonneuve, Apr. 2023 |
| --- | ---: | ---: |
| Numbered article headings, including insertions and repeal markers | 89 | 96 |
| Of those, article headings marked repealed | 2 | 18 |
| Internal article-reference occurrences, after expanding lists and ranges | 95 | 81 |
| Distinct internal source–target pairs | 92 | 78 |
| References to an absent or wholly repealed article | 0 | 0 |
| Explicit numbered-paragraph targets checked | 27 | 21 |
| Of those, missing or repealed numbered-paragraph targets | 0 | 1 |
| Qualified skater references from article 76(2°) to an unnumbered alinéa, traced individually | 1 | 1 |
| External numeric citations, kept separately | 13 | 14 |

The parser checks every occurrence of the French noun *article* in the numbered body, resolves *cet article* in 76(2°) back to 24, and includes Annex A’s explicit reference to article 8. It handles lists, numeric ranges, decimal insertions and cross-page sentences. The numbered-paragraph check covers explicit numeric lists immediately followed by their target article. Same-article references without an article number, most ordinal subclauses, legislative histories and external enactments are outside that test. The [two skater-reference rows](../results/traffic-alineas.csv) also capture article 76, item 2°, its reference to article 24’s second *alinéa*, the source and destination PDF pages, and the opening eight and closing five words of that alinéa. In these two editions each paragraph of article 24 is a single sentence and the second starts on a new line. The extractor checks that layout for this specific pair. The Lean theorem `skating_reference_kept_while_destination_changed` compares the destination and its extracted wording between editions. Reading the French text and the amendment establishes how the paragraph’s legal subject changed.

### Which traffic fines can apply to the same facts?

The [traffic model](../MontrealLaw/TrafficPenaltyConflict.lean) encodes how an ordinary traveller uses a path in the borough, assuming no separate exemption. The classification of the place and vehicle, any breach of the Highway Safety Code’s incorporated bicycle rules, and the offence history are inputs. The bylaw provisions come from the April 2023 consolidation and the [enacted cycling amendment, C-4.1-7, arts. 3–5](https://montreal.ca/reglements-municipaux/recherche/60d7d63ffd6531c24959f02b). The [source manifest](../data/source-manifest.json) pins the two PDFs as `traffic-mhm-2023.pdf` and `mhm-traffic-amendment-7.pdf`.

| Conduct in the April 2023 edition | What the model derives | Source |
| --- | --- | --- |
| Ride an ordinary gasoline motorcycle on a cycle track | Article 24 restricts the modes of travel. This ride triggers the nonpedestrian limb of 78(2°) and the article 24 limb of 89. | [Art. 24, p. 9](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9), [art. 78, p. 22](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22), [art. 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) |
| Walk on a cycle track, then compare the same walk on a multipurpose path | On the cycle track the pedestrian limb of 76(2°) and article 89 both reach the walk. Their first-offence ranges meet at $30. On the multipurpose path the express permission to walk removes the trigger for both. | [Art. 24, p. 9](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9), [art. 76, p. 21](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=21), [art. 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) |
| Inline-skate in a cycle lane and breach an incorporated bicycle rule | Article 24 admits inline skates. The breach of article 24.1 triggers article 89. The old reference in 76(2°) to article 24’s second paragraph is outside the formal penalty model. | [Arts. 24–24.1, pp. 9–10](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=9), [art. 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) |

For the motorcycle example, `motorcycle_no_joint_first_fine` proves that no single first-offence fine in cents fits both printed ranges. If one schedule is selected, `motorcycle_separate_first_fines` exhibits $100 under article 78 and $30 under article 89 for that same ride. On a first repeat exactly $100 meets both. The [complete comparison](conflicts-and-simplifications.md) gives all six intersections. The legal choice of schedule and the outcome of a prosecution remain open. The distinction matters because disjoint ranges alone do not establish contradictory legal obligations.

The cross-reference audit uses the two dated editions above. The borough describes the 2023 consolidation as an unofficial reading aid. Applying any provision today requires checking the relevant enactments and amendments.

### Reproduce the results

Download the base record’s French regulatory text and the borough's French April 2023 consolidation linked above. With Python 3.9 or later, PyMuPDF 1.26.5 and the repository’s Lean toolchain, use the following commands.

```sh
python3 tools/traffic.py "/path/to/base.pdf" "/path/to/borough.pdf"
lake env lean MontrealLaw/Traffic.lean
```

The command verifies both file hashes and compares its outputs byte for byte. [The JSON summary](../results/traffic.json) records the complete hashes and counts. [The article inventory](../results/traffic-articles.csv), [article references](../results/traffic-references.csv), [numbered-paragraph references](../results/traffic-paragraphs.csv) and [external citations](../results/traffic-external.csv) give PDF page numbers. These count the cover and contents pages. The original amending texts were also reviewed on December 8, 2026.

**Where the five fine ranges come from.** The extractor reads the two dollar amounts from the opening lines of articles 76 and 78 and from the three numbered offence-history clauses in article 89. It records the clause, PDF page, lower and upper endpoint in [traffic-tariffs.csv](../results/traffic-tariffs.csv) and generates the five dollar pairs consumed by the fine model. A changed or unrecognized clause label fails extraction. The conversion to cents, who can violate article 24, which schedule mentions that violation and whether to test both schedules together are visible in [the rule model](../MontrealLaw/TrafficPenaltyConflict.lean).

**Executable comparison.** `compareFines` takes a trip and an offence stage. It returns no applicable clause, disjoint applicable ranges, or the full inclusive range they share. `compareFines_correct` proves for every trip, history and whole-cent amount that the computation admits that amount exactly when at least one clause applies and every applicable clause admits it. `noClause_iff` proves that zero applicable clauses is a separate outcome from disjoint ranges. This answers the common-fine question under the stated reading. It does not choose a governing clause.

Run a concrete case from the repository root after `lake build`:

```sh
lake env lean --stdin <<'LEAN'
import MontrealLaw.TrafficPenaltyConflict
open MontrealLaw.TrafficPenaltyConflict
#eval compareFines motorcycleOnTrack .firstOffence
#eval compareFines motorcycleOnTrack .firstRepeat
#eval compareFines ⟨.multipurposePath, .onFoot, false⟩ .firstOffence
LEAN
```

These return disjoint schedules, a shared interval of 10,000–10,000 cents, and no applicable clause, respectively.
