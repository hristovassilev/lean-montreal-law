# Why two neighbours can have different watering schedules at month-end

Montréal’s drinking-water bylaw compares the building number with the **day of the month**. On an established lawn at 21:00 on a dry evening, a resident at 101 can use a portable sprinkler on both July 31 and August 1. Across the street at 100, July 30 passes, neither of the next two nights passes, and August 2 passes again. The example assumes no runoff and no applicable ban.

| Date at 21:00 | 100 | 101 |
| --- | --- | --- |
| July 30 | Pass | Fail |
| July 31 | Fail | Pass |
| August 1 | Fail | Pass |
| August 2 | Pass | Fail |

## What Lean checks

| Source in bylaw 13-023 | How it enters the model |
| --- | --- |
| Art. 3, p. 2 | Residential lawn using municipal drinking water in the City of Montréal. Commercial or institutional horticultural production and fire protection are outside this example. |
| Art. 8, p. 3 | For a portable sprinkler or soaker hose, the regular rule requires dry weather, 20:00–23:00, and matching address and date parity. All examples fix the time at 21:00 on a dry evening. |
| Art. 10, p. 4 | Runoff into the street or onto a neighbouring property defeats the test on any date. |
| Art. 11, p. 4 | A qualifying new lawn can be watered daily during the 15-day period following the start of the work. The same paragraph also covers specified new planting and landscaping, outside this model. A Boolean records whether the new-lawn provision applies. |
| Art. 17, p. 5 | A public notice may prohibit a particular use in a specified sector for a set period. The input is true only if the actual notice covers **this** use, place and time. |

The [Lean file](../MontrealLaw/Water.lean) checks both addresses, the new-lawn exception on a wrong-parity date, and the effect of runoff or a notice for every input. A pass covers only these provisions in the stated scenario. The model does not classify hand watering, automatic irrigation, other municipal requirements, or cases outside the fixed time and weather. It does not calculate a planting date or track active notices.

## Sources

- [Ville de Montréal register, Règlement sur l’usage de l’eau potable (13-023)](https://montreal.ca/reglements-municipaux/recherche/60d7d563fd65310dcd59ec6b). The register lists all boroughs of the City and the administrative consolidation of 3 October 2017, incorporating 13-023-1. Articles 3, 8, 10, 11 and 17 in that PDF are unchanged from the original. The register and consolidation were checked on 8 December 2026. The consolidation carries a disclaimer and directs readers to the adopted texts for legal purposes.
- [City guidance on water use](https://montreal.ca/articles/reglementation-sur-lusage-de-leau-ce-que-vous-devez-savoir-16578), updated 9 June 2026. [City guidance for a watering ban](https://montreal.ca/articles/avis-dinterdiction-darrosage-14903) illustrates why the wording of a notice matters.
