# Why two neighbours can have different watering schedules at month-end

Montréal’s drinking-water bylaw compares the building number with the **day of the month**. On an established lawn at 21:00 on a dry evening, a resident at 101 can use a portable sprinkler on both July 31 and August 1. Across the street at 100, July 30 passes, neither of the next two nights passes, and August 2 passes again. The example assumes no runoff and no applicable ban.

| Date at 21:00 | 100 | 101 |
| --- | --- | --- |
| July 30 | Pass | Fail |
| July 31 | Fail | Pass |
| August 1 | Fail | Pass |
| August 2 | Pass | Fail |

## What the evaluator takes as input

`assessPortable` accepts a local Gregorian date and clock time, the occupant’s numeric address, water source, territory, purpose, equipment, planting, weather, runoff and notice terms. Its answers are `some true` (passes these provisions), `some false` (fails at least one), and `none` (outside the model). The rule applies to a single watering instant. A sprinkler running across the closing time needs to satisfy it throughout the run. [Lean definitions](../MontrealLaw/Water.lean)

| Source in 13-023 | Encoded rule |
| --- | --- |
| Art. 3, p. 2 | The water must come from the aqueduct and the location must be within the City of Montréal. Fire protection and commercial or institutional horticultural production return `none`. Article 16 separately addresses agricultural operations. |
| Art. 8, p. 3 | Portable sprinklers and soaker hoses on vegetation use the local day of the month, the clock and whether it is raining. The established-planting rule requires matching parity, permitted hours and dry weather. Hand watering and automatic irrigation return `none`, since articles 7, 9 and 27 impose different rules. |
| Art. 10, p. 4 | Water flowing into the street or onto a neighbouring property blocks the use, including qualifying new plantings. |
| Art. 11, p. 4 | A new lawn, a new planting of trees or shrubs, or new landscaping can qualify for 15 days after the beginning of seeding, planting or sod work. The evaluator uses the work’s actual start and the watering date. The work type and the classification of the planting remain facts to supply. |
| Art. 17, p. 5 | For each public notice, supply whether its terms cover this use and sector, and its effective local start and end. The evaluator checks each notice against the actual watering time. The input end is the first instant at which the notice no longer applies. |

`established_article8_iff` proves that for **every** in-scope ordinary planting, the use passes exactly when all five conditions hold: correct address parity, permitted hours, dry weather, no runoff, and no applicable notice in effect. On July 15 at 21:00, changing only rain, parity, runoff or a covering notice can turn a pass into a failure. A notice covering another sector has no effect. Those examples and the two addresses above examine compatibility and consequences of the translated rules. [Lean proofs](../MontrealLaw/Water.lean)

## Clock and calendar boundaries

Article 8 gives the hours as 20:00 to 23:00. Both modeled endpoint conventions include 20:00 and 22:59:59. Both exclude 19:59:59 and 23:00:01. The caller can test whether the exact instant 23:00:00 is included. Neither convention permits watering throughout the 23:00 hour.

For article 11’s *15 jours suivant le début des travaux*, the `followingDate` convention counts the next civil date as day one. The `startDate` sensitivity check counts the start date as day one, once work begins. Both use valid local calendar dates across month and year boundaries. These are explicit counting choices for the comparison. An authoritative interpretation could settle the choice. The clock inputs assume unambiguous local civil times.

| Work starts July 31 at 14:00 | Count the start date | Count the following date |
| --- | --- | --- |
| July 31, 09:00 | Outside | Outside |
| July 31, 21:00 | Inside | Outside |
| August 14, 21:00 | Inside | Inside |
| August 15, 21:00 | Outside | Inside |
| August 16, 21:00 | Outside | Outside |

## What article 11 changes

Article 11 allows daily watering of qualifying new plantings and opens with *Malgré les articles 8 et 9*. All modeled readings waive date parity. The separate `hours` and `rain` settings let a reader test whether the time window and dry-weather requirement survive. All readings agree at 21:00 on a dry evening. At a rainy noon on July 15, a lawn newly seeded July 2 at number 100 passes only under the reading that lifts **both** restrictions, assuming no runoff or covering notice. The theorem `new_lawn_rainy_noon` checks that statement under every modeled interpretation. Deciding which reading governs requires legal interpretation. [City guidance comparison](water-guidance.md)

To evaluate a different case in a Lean file, run `lake env lean Example.lean` from the project. This example evaluates to `some false` because it is raining on an established lawn.

```lean
import MontrealLaw.Water
open Std.Time MontrealLaw.Water

#eval assessPortable
  { now := datetime("2026-07-15T21:00:00"), address := 101,
    equipment := .portableSprinkler, planting := .ordinaryVegetation, weather := .raining,
    inCity := true, aqueductWater := true, purpose := .ordinary, runoff := false, notices := [] }
  { closing := .exclude, firstWorkDay := .followingDate, hours := .retainWindow, rain := .retainDryWeather }
```

## Sources

- [Ville de Montréal register, Règlement sur l’usage de l’eau potable (13-023)](https://montreal.ca/reglements-municipaux/recherche/60d7d563fd65310dcd59ec6b). The register lists all boroughs of the City and the administrative consolidation of 3 October 2017, incorporating 13-023-1. Articles 3, 8, 10, 11 and 17 in that PDF are unchanged from the original. The register and consolidation were checked on 8 December 2026. The consolidation carries a disclaimer and directs readers to the adopted texts for legal purposes.
- [City guidance on water use](https://montreal.ca/articles/reglementation-sur-lusage-de-leau-ce-que-vous-devez-savoir-16578), updated 9 June 2026. [City guidance for a watering ban](https://montreal.ca/articles/avis-dinterdiction-darrosage-14903) illustrates why the wording of a notice matters.
