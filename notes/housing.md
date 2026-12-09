# Heating an ordinary Montréal dwelling

The [City's register for bylaw 03-096](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) identifies the September 1, 2026 administrative consolidation and its latest amendment, 03-096-10. Select **03-096 - Codifié 1er septembre 2026.pdf** under **Codifications administratives**. The regulation applies across the City's boroughs. The scope and exclusions appear in sections 3–6, including the narrower list of provisions for an artist's live-in studio in § 5.1. This model assumes an ordinary apartment covered by the heating rules. It also assumes the director has imposed no alternative measure under § 18.1 (p. 5), which gives the director discretion when the prescribed conditions cannot reasonably be applied.

| Provision | What the legal text says | What the model checks |
| --- | --- | --- |
| § 1, pp. 1–2 | Habitable spaces include spaces for cooking, eating, sleeping and living. Bathrooms, closets and laundry rooms are among the exclusions. | Room classification is a supplied fact. An unused bedroom in an occupied apartment does not become a vacant dwelling merely because nobody is in that room. |
| §§ 34, 37, pp. 10, 12 | A dwelling needs working permanent heating capable of maintaining 21°C in its habitable spaces until the outdoor temperature drops below −23°C. Measure at the centre of each habitable space, one metre above the floor. | The test separates working equipment from its numerical capacity. At −23.0°C the 21°C requirement still applies. At −23.1°C this wording supplies no numerical fallback for an occupied habitable room. |
| § 38, p. 12 | A vacant dwelling or non-habitable space must have permanent heating that maintains at least 15°C. The provision gives no outdoor cutoff. | For either category, the model applies the floor to the temperature actually maintained. The test has no outdoor-temperature input. |

**Why the distinction matters.** The City's [tenant guide](https://montreal.ca/articles/locataire-vous-avez-droit-un-logement-en-bon-etat-98493) describes extreme cold as −23°C or less and says a dwelling may be less warm than usual. The regulation uses a strict inequality. It also asks what the installation *can maintain*. A single 20°C reading cannot establish that capacity by itself. Conversely, if the system can maintain only 20°C in a bedroom at −23°C outside, a living room that reaches 22°C does not cure the shortfall.

[The Lean proofs](../MontrealLaw/Housing.lean) cover the exact cutoff, equipment failure at every outdoor temperature, and the failure of whole-dwelling averaging. Section 37’s capacity test uses the outdoor-temperature threshold directly. A separate section 38 test accepts 15.0°C and rejects 14.9°C in either covered area using the temperature maintained by the permanent installation. The examples use temperatures exact to tenths of a degree and do not prescribe rounding or model instrument error. They do not determine health risks, responsibility for heating bills, lease remedies or compliance with other laws.

## Can the 10°C and 15°C duties both be met?

Take a wholly vacant apartment building designed for heating. Assume an ordinary vacant dwelling covered by § 38, a common indoor temperature throughout the building, and the measurement location specified by the building rule. Section 14 requires permanent equipment in good condition capable of maintaining at least 10°C, and the actual temperature must stay at or above 10°C at all times. Section 38 requires permanent equipment that maintains at least 15°C in the vacant dwelling. Section 37 describes heating capacity for an occupant. The occupied-room model above does not determine whether a separate capacity duty continues during vacancy. [Building bylaw 23-016, § 14, January 2026 consolidation, p. 4](https://montreal.ca/reglements-municipaux/recherche/65367ccbb478251f58c8e622) · [Housing bylaw 03-096, §§ 37–38, September 2026 consolidation, p. 12](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96)

| Constant temperature, permanent working system capable of 21°C | Building § 14 | Dwelling § 38 |
| --- | --- | --- |
| 12°C | Pass | Fail |
| 15°C | Pass | Pass |

The theorem `overlapping_floors_iff` covers every spatially uniform temperature history the heating system can sustain. Given that premise, the two selected duties hold together exactly when the equipment is permanent and working and the maintained temperature stays at or above 15°C. The 15°C example is a witness that the two minima are compatible. For a building with different temperatures in different rooms or units, a measurement in one apartment cannot stand in for the others. [Lean definitions and proofs](../MontrealLaw/Housing.lean)

The [source manifest](../data/source-manifest.json) records both PDF digests. The housing consolidation attributes the current wording of §§ 37–38 to amendment 03-096-10, s. 6.
