# When does a tree permit apply in Le Sud-Ouest?

Checked December 8, 2026. The [borough’s private-tree permit guide](https://montreal.ca/demarches/demander-un-permis-dabattage-darbre-sur-un-terrain-prive?arrondissement=SO), updated October 2, 2026, covers trees other than ash. These findings concern private land in Le Sud-Ouest. The page opens with general advice to obtain a permit. The discrepancy occurs in its list of size thresholds for this borough.

[Dated screenshot of the City guide](sud-ouest-permit-guide-2026-12-08.jpg). On December 8, 2026 the page displayed **Le Sud-Ouest** directly above the diameter, fill, branch and root thresholds. The cropped excerpt is provided for source verification. Source credit belongs to Ville de Montréal.

## Where the thresholds differ

| If a resident plans to… | What the guide says | What the bylaw says |
| --- | --- | --- |
| Fell a non-ash tree measuring exactly **8 cm** at chest height and **9 cm** at 15 cm above ground | The listed sizes are **more than** 8 cm or **more than** 10 cm. Neither test catches this tree. | [Certificate bylaw RCA11 22007](https://montreal.ca/reglements-municipaux/recherche/60d7ce77fd6531996059cb4c), arts. 1 and 34.18, pp. 2 and 14. The exemption requires **both** measurements to fall below their respective thresholds. This tree requires a certificate. The same issue arises at exactly 10 cm at stump height. |
| Cover the root system of a large non-ash tree with **exactly 20 cm of fill**, including the ground beneath its crown | The guide lists raising the ground beneath the crown by **more than** 20 cm. | [Zoning bylaw 01-280, art. 397(4), p. 147](https://www1.ville.montreal.qc.ca/CartesInteractives/sud-ouest/doc/REGLEMENT_URBANISME_SO.PDF#page=147) classifies covering the root system with **20 cm or more** of fill as felling. Article 397.1 restricts when a tree of the specified size may be felled. |
| Remove exactly **half of the living crown**, also amounting to half of all branches | The branch-count test starts at **50%**, including equality. | [Art. 397(1)](https://www1.ville.montreal.qc.ca/CartesInteractives/sud-ouest/doc/REGLEMENT_URBANISME_SO.PDF#page=147) specifies **more than 50% of the living crown**. Counting branches can also give a different result from measuring the share of the living crown removed. |
| Sever exactly **40% of the root system**, without compromising anchoring roots or eliminating the tree | The guide includes **40%** in its root-cutting test. | [Art. 397(3)](https://www1.ville.montreal.qc.ca/CartesInteractives/sud-ouest/doc/REGLEMENT_URBANISME_SO.PDF#page=147) specifies **more than 40% of the root system**. Equality alone does not trigger this paragraph. |

The [Lean proof](../MontrealLaw/TreePermit.lean) checks every pair of exact rational diameters measured at 1.3 m and 15 cm. The certificate exemption and the zoning size condition agree. The guide’s size bullet misses a covered tree exactly when at least one diameter equals its cutoff and neither exceeds it. A tree measuring 8 cm and 11 cm, for example, still appears in the guide because its stump diameter exceeds 10 cm.

**Suggested French wording**

> Avant d’abattre un arbre, obtenez un certificat si son tronc mesure au moins 8 cm de diamètre à 1,3 m du sol, ou au moins 10 cm de diamètre à hauteur de souche (au plus 15 cm du sol). Recouvrir le système racinaire d’au moins 20 cm de remblai compte aussi comme un abattage.

In the pruning bullets, use « plus de la moitié de la ramure vivante » and « plus de 40 % du système racinaire ». Retain the other grounds. Severing anchoring roots in a way that impairs stability and other actions that eliminate the tree remain independent grounds under art. 397(2) and (5).

## Does article 397.1 prohibit the proposed operation?

The [Lean model](../MontrealLaw/TreePermit.lean) follows a proposed operation from the site facts to a decision under article 397.1. Article 397 counts ordinary felling and five further kinds of work as felling, including covering the root system with at least 20 cm of fill. If the operation is felling and either diameter reaches its cutoff, article 397.1 prohibits it unless one of six grounds applies. The adopted text and the consolidation agree on these paragraphs. [Amendment 01-280-65, art. 36, pp. 9–10](https://montreal.ca/reglements-municipaux/recherche/639c90d4fc7eaf59ffdad865) · [August 2025 consolidation, pp. 147–148](https://www1.ville.montreal.qc.ca/CartesInteractives/sud-ouest/doc/REGLEMENT_URBANISME_SO.PDF#page=147)

| Ground | Facts the decision uses |
| --- | --- |
| 1° Condition of the tree | Dead or in irreversible decline. |
| 2° Proposed construction or retaining wall | Inside the footprint, or less than 3 m away. Fences, signs, pools, terraces and outbuildings are excluded from the construction category for this paragraph. If several works are proposed, the distance must qualify for an eligible work. |
| 3° Front-yard access | The tree stands in the footprint of an outdoor path to a building entrance, in the front yard, and no other space on the lot is available for the path. |
| 4° Arboricultural study | An expert’s study supports removal because of irreversible disease, an uncorrectable structural deficiency affecting stability, or serious damage the tree causes to property. The model requires a qualifying conclusion from the study. Ordinary inconveniences such as shade or leaf fall do not qualify as serious property damage. |
| 5° Risk of spread | Felling is necessary because the tree risks spreading disease or an invasive alien species. Replacement is mandatory in this case, including when another ground also applies. |
| 6° Shore access | Felling is necessary to create a five-metre-wide opening giving access to the water, on a shore with a slope below 30%. The text specifies a width of 5 m. If the decision turns on treating some other width as eligible, the model returns that question for interpretation. |

**One operation, three outcomes.** Take an otherwise healthy non-ash tree measuring 8 cm at 1.3 m and 9 cm at stump height. The proposed work covers its roots with 20 cm of fill. With no other ground, a proposed building 2.99 m from the tree supplies ground 2°. Moving the building to exactly 3 m leaves the operation prohibited under article 397.1. Putting a swimming pool over the tree instead also leaves it prohibited under that article. Each result has a checked Lean witness.

The theorems `express_assessment_iff` and `prohibited_assessment_iff` characterize these two outcomes for every modeled case against a separate, paragraph-by-paragraph specification. Theorems also cover cutting exactly 40% of roots, impaired anchoring roots, an alternative site for the front path, and the distinction between an arborist finding serious damage and an arborist recording ordinary inconvenience.

The decision rejects negative diameters, distances, fill depths, access widths and grades, and any share of the crown or root system outside 0–100%. A shore grade above 100% is physically possible and is accepted as a measurement. The inputs assume the stated facts are known. Someone must establish the measurements, diagnosis, effect on stability, availability of another path and the actual conclusions of any expert study. An applicable zoning ground alone does not issue a certificate. Article 397 extends the meaning of felling for its own zoning chapter. The separate certificate bylaw sets its own application and issue conditions. The assessment also leaves other replacement and tree-protection rules to their own provisions.

## Two changes to the application page

1. **Show the documents for the applicant’s reason.** The guide lists an expert report among the required documents. Under [RCA11 22007, art. 34.19(2)(c), (d) and (g), p. 15](https://montreal.ca/reglements-municipaux/recherche/60d7ce77fd6531996059cb4c), the paths differ. The three cases in zoning art. 397.1(2), (3) and (6) call for a scale plan of the proposed works, a photo and, where applicable, a tree-protection plan. The expert-report provision applies to the other cases, with an ash exception. For example, the plan-and-photo path covers a tree inside a proposed building footprint. Ask « Pourquoi devez-vous enlever l’arbre ? » and show that path alongside common documents. Keep the borough’s power to request additional information needed to assess compliance.
2. **Put both expiry conditions on the permit and the page.** The guide mentions 12 months. Under [RCA11 22007, art. 34.21, p. 15](https://montreal.ca/reglements-municipaux/recherche/60d7ce77fd6531996059cb4c), a certificate for a tree in a construction footprint also expires when the construction permit lapses. An owner can therefore lose the tree authorization before month 12. The guide could add « Si l’arbre se trouve dans l’aire d’implantation d’une construction, le certificat expire aussi dès que le permis de construction devient périmé. »

## Source record

For the certificate bylaw, open **Codifications administratives** in the [municipal register](https://montreal.ca/reglements-municipaux/recherche/60d7ce77fd6531996059cb4c) and select **RCA11 22007 Certificatautorisation comprenant 01-280-75.pdf**. For the zoning definitions, the [adopted amendment 01-280-65](https://montreal.ca/reglements-municipaux/recherche/639c90d4fc7eaf59ffdad865), art. 36, pp. 9–10, and the [August 2025 administrative consolidation](https://www1.ville.montreal.qc.ca/CartesInteractives/sud-ouest/doc/REGLEMENT_URBANISME_SO.PDF#page=147) agree on the thresholds. An application still has to meet the grounds for authorization. A size threshold alone does not entitle an owner to fell a tree.
