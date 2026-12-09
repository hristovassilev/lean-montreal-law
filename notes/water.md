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
| Art. 8, p. 3 | For a portable sprinkler or soaker hose, the regular rule requires dry weather, 20:00–23:00, and matching address and date parity. The model assumes dry weather and takes as input whether the time lies within the window. The month-end examples fix the time at 21:00. |
| Art. 10, p. 4 | Runoff into the street or onto a neighbouring property defeats the test on any date. |
| Art. 11, p. 4 | A qualifying new lawn can be watered daily during the 15-day period following the start of the work. The same paragraph also covers specified new planting and landscaping, outside this model. A Boolean records whether the new-lawn provision applies. |
| Art. 17, p. 5 | A public notice may prohibit a particular use in a specified sector for a set period. The input is true only if the actual notice covers **this** use, place and time. |

The month-end examples use consecutive civil dates supplied by the reader. Lean checks the address and day parity, the new-lawn exception, and the effect of runoff and notices. A pass covers these provisions under the stated assumptions. Hand watering, automatic irrigation, rainfall, eligibility dates and the contents of notices are outside the model. [Lean file](../MontrealLaw/Water.lean)

## When does the reading of article 11 change the answer?

Article 11 allows daily watering of qualifying new lawns and opens with *Malgré les articles 8 et 9*. Does that also lift the regular hours? Both readings agree at 21:00, even on a wrong-parity date. At noon on a dry day, keeping the hours makes watering a qualifying new lawn fail. Waiving them makes it pass if there is no runoff or applicable notice.

The theorem `hours_readings_differ_iff` proves exactly when the two readings produce different outcomes across the model. The readings differ exactly when the time is outside the window, the new lawn qualifies, and neither runoff nor an applicable notice independently blocks watering. The result identifies the question on which a legal interpretation matters. It supplies no authority for choosing a reading. [Lean file](../MontrealLaw/Water.lean) · [City guidance comparison](water-guidance.md)

## Sources

- [Ville de Montréal register, Règlement sur l’usage de l’eau potable (13-023)](https://montreal.ca/reglements-municipaux/recherche/60d7d563fd65310dcd59ec6b). The register lists all boroughs of the City and the administrative consolidation of 3 October 2017, incorporating 13-023-1. Articles 3, 8, 10, 11 and 17 in that PDF are unchanged from the original. The register and consolidation were checked on 8 December 2026. The consolidation carries a disclaimer and directs readers to the adopted texts for legal purposes.
- [City guidance on water use](https://montreal.ca/articles/reglementation-sur-lusage-de-leau-ce-que-vous-devez-savoir-16578), updated 9 June 2026. [City guidance for a watering ban](https://montreal.ca/articles/avis-dinterdiction-darrosage-14903) illustrates why the wording of a notice matters.
