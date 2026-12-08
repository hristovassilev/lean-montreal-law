# Heating an ordinary Montréal dwelling

The [City's register for bylaw 03-096](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) identifies the September 1, 2026 administrative consolidation and its latest amendment, 03-096-10. Select **03-096 - Codifié 1er septembre 2026.pdf** under **Codifications administratives**. The regulation applies across the City's boroughs. The scope and exclusions appear in sections 3–6. This model assumes an ordinary dwelling covered by the regulation. It does not classify institutional, tourist or health-care facilities.

| Provision | What the legal text says | What the model checks |
| --- | --- | --- |
| § 1, pp. 1–2 | Habitable spaces include spaces for cooking, eating, sleeping and living. Bathrooms, closets and laundry rooms are among the exclusions. | Room classification is a supplied fact. An unused bedroom in an occupied apartment does not become a vacant dwelling merely because nobody is in that room. |
| §§ 34, 37, pp. 10, 12 | A dwelling needs working permanent heating capable of maintaining 21°C in its habitable spaces until the outdoor temperature drops below −23°C. Measure at the centre of each habitable space, one metre above the floor. | The test separates working equipment from its numerical capacity. At −23.0°C the 21°C requirement still applies. At −23.1°C this wording supplies no numerical fallback for an occupied habitable room. |
| § 38, p. 12 | A vacant dwelling or non-habitable space must have permanent heating that maintains at least 15°C. The provision gives no outdoor cutoff. | Both categories retain the same numerical target even at −23.1°C. |

**Why the distinction matters.** The City's [tenant guide](https://montreal.ca/articles/locataire-vous-avez-droit-un-logement-en-bon-etat-98493) describes extreme cold as −23°C or less and says a dwelling may be less warm than usual. The regulation uses a strict inequality. It also asks what the installation *can maintain*. A single 20°C reading cannot establish that capacity by itself. Conversely, if the system can maintain only 20°C in a bedroom at −23°C outside, a living room that reaches 22°C does not cure the shortfall.

[The Lean proofs](../MontrealLaw/Housing.lean) cover the exact cutoff, equipment failure at every outdoor temperature, and the failure of whole-dwelling averaging. The examples use temperatures exact to tenths of a degree and do not prescribe rounding or model instrument error. They do not determine health risks, responsibility for heating bills, lease remedies or compliance with other laws.

The consulted PDF has SHA-256 `77534d18ceb6d4fa7cbc37b47872e475a72c88187b29948c6f88e7118cba30a2`. The consolidation attributes the current wording of §§ 37–38 to amendment 03-096-10, s. 6.
