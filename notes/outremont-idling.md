# How long can a parked car idle in Outremont?

**Ten seconds per 60 minutes** is the general limit for a stationary vehicle’s combustion engine in Outremont under [AO-637, art. 32](https://montreal.ca/reglements-municipaux/recherche/68f902d110de8dc027c8720d). Montréal’s citywide [French](https://montreal.ca/articles/marche-au-ralenti-des-vehicules-moteur-97236) and [English](https://montreal.ca/en/articles/motor-vehicle-idling-97236) guides give gasoline engines three minutes per 60 minutes and omit Outremont from the named borough exceptions. The citywide maximum would lead a driver to believe that idling for one minute is allowed. Keeping the engine off meets both published limits. The discrepancy is in what the guide tells a driver about Outremont.

The [borough’s own notice](https://montreal.ca/articles/outremont-apres-10-secondes-coupe-le-moteur-90702) gives the correct ten-second figure but describes the rule as operating between 0°C and 25°C. Going outside that range does not switch off art. 32. Under art. 33(11), the longer allowance applies only when the engine is running to heat or cool the vehicle because someone is inside. Even then, the allowance is capped at three minutes per 60 minutes. Exactly 0°C and exactly 25°C fall within the ordinary ten-second rule. Article 34 uses the hourly Environment Canada temperature at Montréal–Trudeau airport.

| One minute of idling in Outremont | Result under AO-637 |
| --- | --- |
| A gasoline car is parked at the curb at 15°C while its driver waits for a passenger. | Exceeds the ten-second limit. The citywide guide’s three-minute figure would lead the driver to the opposite conclusion. |
| The same car is empty at 30°C, with the engine and air conditioning on before the driver returns. | Exceeds the ten-second limit. With nobody inside, the cooling exception cannot apply. |
| At 30°C a passenger stays inside the parked car and the engine runs to cool the cabin for that passenger. | Within the three-minute allowance, assuming no other idling in the same 60-minute period. |

These examples assume a conventional gasoline car with no other applicable exception. A vehicle held at a traffic light or in congestion is excluded under art. 33(4). If frost or freezing rain makes driving unsafe, art. 33(5) allows the time necessary to make driving safe. Electric and hybrid vehicles are excluded under art. 33(7). Article 33 lists additional exclusions for particular vehicle uses.

## Executable rule

[Idling.lean](../MontrealLaw/Idling.lean) computes one of three results under articles 32–34: outside the rule, ten seconds, or 180 seconds. It accepts a total in exact fractional seconds for a specified 60-minute period, the month, the hourly airport temperature, vehicle facts and reasons for running the engine. It represents all eleven article 33 paragraphs. The theorem `exceeds_iff_nuisance` proves that the result agrees with a separate clause-by-clause proposition for every modelled input. The ordinary gasoline examples compare it with the city guide’s nominal three-minute figure. Other city-guide vehicle categories and exceptions are outside that comparison.

The circumstances must hold for the time assessed. For example, the frost provision lasts only as long as necessary for safe driving. A single call cannot allocate time across a wait during which the vehicle changes use or the need to clear frost ends. The model takes a chosen hour and its observed total as inputs; it does not establish the facts from engine logs or decide how an enforcement authority selects the period.

## Suggested wording for the citywide guide

> **Outremont.** Pour une voiture à essence non hybride à l’arrêt, la limite est de 10 secondes par période de 60 minutes. S’il fait moins de 0 °C ou plus de 25 °C, le moteur peut tourner jusqu’à 3 minutes par période de 60 minutes pour chauffer ou climatiser l’habitacle lorsqu’une personne s’y trouve. Si la voiture est vide, cette exception ne s’applique pas. Consultez l’article 33 pour les autres exceptions, notamment en cas d’embouteillage, de feu de circulation, de givre ou de verglas.

Use the same text on the borough page and link both language versions of the citywide guide to the local rule. No amendment is needed to correct either page.

**Source record.** Checked December 8, 2026. The citywide guides were updated August 19, 2025. The borough notice was updated May 28, 2025. In the [city register](https://montreal.ca/reglements-municipaux/recherche/68f902d110de8dc027c8720d), select the September 2025 administrative consolidation of *Règlement sur les nuisances et la propreté* (AO-637). Articles 32–34 are on printed pages 17–18 (PDF pages 18–19). The registry lists October 31, 2025 as the publication and effective date for this record. The [borough council record](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Out/CA_Out_ODJP_ORDI_2024-05-07_19h00_FR.pdf#page=101) confirms the underlying bylaw was adopted February 6, 2024.
