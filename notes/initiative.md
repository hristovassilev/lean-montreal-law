# How many signatures does a Montréal petition need?

Under Montréal bylaw 05-056, Annex B, residents can petition for a public consultation. The initial project needs 25 eligible signers. If it is accepted and a public notice opens the collection period, the full petition for a central matter needs 15,000 signatures. For a borough matter the figure is 5% of eligible residents, capped at 5,000. The notice gives the exact number and deadline. A compliant petition obliges the authority to hold a consultation. Its report makes recommendations and has no decision-making force.

## Anjou merits a second look

The [City’s public guide](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative), updated August 21, 2026, lists **5,000** beside Anjou. Québec’s [2026 borough population decree, p. 7332](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/gazette/pdf_encrypte/lois_reglements/2025F/86980.pdf#page=25) lists **45,817 residents of all ages**. Counting every one as eligible and even rounding the percentage upward would give only **2,291**. The Lean theorem proves that 2,291 already reaches 5% for *any* eligible population up to 45,817.

The decree is a cross-check. Article 15 calls for the city's borough socioeconomic profiles based on the latest available Statistics Canada data. For independent context, the [borough’s May 2024 council papers, PDF p. 28](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Anj/CA_Anj_ODJP_ORDI_2024-05-07_19h00_FR.pdf#page=28) give **43,243** as Anjou’s total population. The listed 5,000 is difficult to reconcile with either source. A [historical City guide, Appendix 1](https://ocpm.qc.ca/sites/default/files/pdf/P58/1b5.pdf#page=17), listed 1,742 for Anjou. That figure is historical and should not be used today. We have no clerk’s determination for a live Anjou petition. Organizers should use the number in their article 10 notice and ask the borough clerk to reconcile any discrepancy. **2,291 is an upper-bound illustration only.**

## What the model checks

**Can both minimums be met?** Yes. Given at least 5,000 eligible residents, 5,000 signatures satisfy both the guide’s minimum and the article 15 benchmark. The disputed question is whether 5,000 are *necessary*. Under the model's whole-signature convention, 5,000 is the smallest count that works exactly when the eligible population exceeds 99,980. At 99,980, precisely 4,999 signatures suffice. Compare the general proofs `guide_and_borough_benchmark_can_both_be_met` and `five_thousand_is_minimum_iff` with the conditional Anjou calculation above.

| Provision of Annex B | Rule and consequence |
| --- | --- |
| Art. 1 | A natural person aged 15 or older living in the relevant territory may sign. A 15-year-old borough resident meets those conditions. A 14-year-old resident and a 15-year-old nonresident each fail one. |
| Art. 3(9°) | For one completed earlier project on the same subject, the guide's two-year screen excludes a case the bylaw would leave unaffected exactly when the project was received in the two-year window and its launch notice was never published. Other grounds may still exclude the new project. [Compare the guide and the consolidated text](petition-guidance.md#3-receipt-alone-does-not-trigger-the-two-year-exclusion). |
| Arts. 3(3), 6(3), 15 | A subject that is essentially budgetary, such as taxation, is excluded. More signatures cannot cure that exclusion. A project with a financial cost is not automatically essentially budgetary. |
| Arts. 6(3), 10, 15 | 24 eligible signers fall short of the initial count and 25 meet it. Even 25 valid signatures on the chosen medium fall short of the 15,000 required for a full central petition. Its 90-day signing period starts on publication of the notice. |
| Arts. 11, 13, 15 | Only one official medium can be used for a petition. With 7,500 signatures on paper and 7,500 electronically, neither medium supplies the 15,000 needed for a central matter. |
| Art. 15 | Once a borough has at least 100,000 eligible residents, 5,000 signatures meet the numerical rule and every smaller count falls short in the model. |

[Read the Lean definitions and proofs](../MontrealLaw/Initiative.lean). The borough benchmark tests whether a whole number reaches the unrounded percentage or the cap. This is a conservative way to compare figures without claiming how the clerk rounds fractional results.

## Filing during an election

Annex B, article 5, governs both filing and signature collection. In a general municipal election year, the initial project cannot be filed from January 1 through November 15. A borough by-election bars filing during its electoral period. Calling a by-election also suspends the initiative procedure until the day after polling, and nobody may solicit signatures during the suspension. The guide uses the January–November filing window for both election types. [Article 5, PDF p. 88](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=88) · [City filing guide, August 21, 2026](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative)

The municipal election office published a calendar that illustrates both directions of the difference. In L’Île-Bizard–Sainte-Geneviève, the mayor resigned August 24, 2023, the electoral period opened November 3, and polling took place December 17. The following are hypothetical filing dates under the two texts, using this borough's election. No actual filing or refusal is alleged. [Élections Montréal, November 3, 2023](https://elections.montreal.ca/fr/communique-debut-de-la-periode-electorale-et-etapes-menant-a-lelection-partielle-du-17-decembre-a-la-mairie-de-larrondissement-de-lile-bizard-sainte-genevieve/)

| Filing date | 2026 guide’s election-year screen | Article 5 screen |
| --- | --- | --- |
| March 1, 2023 | Hold | Clear. The office had yet to become vacant. |
| December 1, 2023 | Clear | Hold. The borough was in its electoral period. |
| January 10, 2024 | Clear | Clear. The election and suspension had ended. |

`Election.island_calendar_witnesses` proves all three outcomes for every possible call date between the vacancy and the poll. `guide_only_hold_iff` characterizes every day the guide would hold a filing that article 5 clears, across any list of applicable by-elections. `after_annual_window` proves that, after November 15, an electoral period or an ongoing by-election suspension can still bar filing. Clearing article 5 means the application advances to the other admissibility conditions.

**Scope and timing.** The election list is an input for the particular petition. Article 5 does not expressly settle the reach of one borough's by-election into other boroughs or a central petition. The examples concern the affected borough. The comparison assigns a by-election to the year of its poll. Calendar dates refer to the period before polls close on polling day. The code tests both possible day-level endpoints for *jusqu’au jour suivant le jour du scrutin* and proves they differ only on the day immediately after the poll. All three examples fall outside that boundary.

## Sources and limits

The [City's administrative consolidation of 05-056, April 26, 2021](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=86) reproduces Annex B. Its definitions begin on PDF page 86 and the signature formula is on page 90. Articles 1, 3, 5, 6, 10–16 and 21 identify the rules used here. The consolidation includes amendments through 05-056-6 and carries the City’s warning that the enacted instruments control. The [enacted 2009 amending bylaw](https://ocpm.qc.ca/sites/default/files/pdf/P99/5.15_reglement_05_056_1_droit_initiative_matiere_consult_publ.pdf) introduced Annex B. Its original text predates the electronic procedure, so use the later consolidation for the one-medium rule. The [2026 city instructions](https://montreal.ca/en/submit-application-public-consultation-using-right-initiative) describe the current public process. Election sources reviewed December 9, 2026.

Real applications also require an eligible subject within the correct body's jurisdiction, the prescribed form, valid declarations, and compliance with filing and election-period rules. Annex B provides for annual consultation limits and deferral. Signature totals in the examples assume distinct, otherwise eligible signers on the designated official form during the authorized period. The module makes no finding about an actual petition, about the legality of a clerk’s action, or about a policy's eventual adoption.


The City also publishes the [standalone April 26, 2021 consolidation](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/60d76e7dfd65317d6f57af60). The PDF checked on December 9, 2026 has 115,790 bytes and SHA-256 `4c2748e3a9e9eb2d1527d3a27d07f9c186816ce85bc216abeac8e76279e41be8`. Annex B starts on PDF page 21, the election provision on page 24 and the signature thresholds on page 26. It supplements the 19-file source pack.
