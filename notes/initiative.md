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

## Sources and limits

The [City's administrative consolidation of 05-056, April 26, 2021](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=86) reproduces Annex B. Its definitions begin on PDF page 86 and the signature formula is on page 90. Articles 1, 3, 6, 10–16 and 21 identify the rules used here. The consolidation includes amendments through 05-056-6 and carries the City’s warning that the enacted instruments control. The [enacted 2009 amending bylaw](https://ocpm.qc.ca/sites/default/files/pdf/P99/5.15_reglement_05_056_1_droit_initiative_matiere_consult_publ.pdf) introduced Annex B. Its original text predates the electronic procedure, so use the later consolidation for the one-medium rule. The [2026 city instructions](https://montreal.ca/en/submit-application-public-consultation-using-right-initiative) describe the current public process. Sources reviewed December 8, 2026.

Real applications also require an eligible subject within the correct body's jurisdiction, the prescribed form, valid declarations, and compliance with filing and election-period rules. Annex B provides for annual consultation limits and deferral. Signature totals in the examples assume distinct, otherwise eligible signers on the designated official form during the authorized period. The module makes no finding about an actual petition, about the legality of a clerk’s action, or about a policy's eventual adoption.
