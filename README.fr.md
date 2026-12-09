# Lire les règlements de Montréal

[English](README.md) · [Constats et sources](notes/) · [Ce que Lean démontre](notes/proof-coverage.md) · [Télécharger le catalogue](data/catalogue.csv) · [Refaire les vérifications](#refaire-les-vérifications)

Le catalogue des règlements de Montréal compte près de 30 000 fiches. On y trouve un règlement de la circulation qui prévoit deux fourchettes d’amendes pour la même infraction à moto. On y trouve aussi une subvention au logement adoptée en 2021 qui, à lire le fichier, prendrait effet en 2099. La Ville explique cette date sur son site. L’explication ne figure pas dans le fichier de données.

J’ai utilisé Python pour vérifier chaque fiche et chaque lien du catalogue publié le 7 décembre 2026. Pour neuf sujets, j’ai aussi traduit certaines dispositions en [Lean](https://lean-lang.org/), un logiciel qui vérifie des démonstrations mathématiques. J’ai relevé des renvois périmés et des écarts entre des règlements et les guides de la Ville. **Je n’ai trouvé aucun cas où il serait impossible de respecter une obligation légale sans en enfreindre une autre.**

## Quelle amende pour une moto sur une piste cyclable?

Dans Mercier–Hochelaga-Maisonneuve, l’article 24 du règlement C-4.1 interdit à un motocycliste ordinaire de rouler sur une piste cyclable avec une moto à essence. Dans la codification d’avril 2023, deux articles prévoient une amende pour cette infraction.

| | Article 78 (2°) | Article 89 | Montants possibles selon les deux articles |
| --- | ---: | ---: | ---: |
| Première infraction | 100 à 200 $ | 30 à 50 $ | Aucun |
| Première récidive | 100 à 200 $ | 50 à 100 $ | 100 $ seulement |
| Récidive subséquente | 100 à 200 $ | 100 à 200 $ | 100 à 200 $ |

En 2013, l’arrondissement a réécrit l’article 24 et ajouté l’article 89 sous une rubrique consacrée au remorquage. L’ancien tarif de l’article 78 figure toujours dans le texte de 2023. Pour une première infraction, une amende de 30 $ entre dans la fourchette de l’article 89, et une amende de 100 $, dans celle de l’article 78. **Aucun montant ne respecte les deux à la fois.** Lean le démontre au cent près. Savoir quel article appliquer à un constat d’infraction relève de l’interprétation juridique. [Article 78, p. 22](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22) · [Article 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) · [Modification de 2013](https://montreal.ca/reglements-municipaux/recherche/60d7d63ffd6531c24959f02b) · [Montants relevés](results/traffic-tariffs.csv) · [Preuve en Lean](MontrealLaw/TrafficPenaltyConflict.lean) · [Deux modifications possibles](notes/conflicts-and-simplifications.md)

La même modification a déplacé la règle sur les patins à roues alignées à l’article 24.1. L’article 76 (2°), qui prévoit l’amende, renvoie encore au deuxième alinéa de l’article 24. En 2001, cet alinéa demandait aux patineurs de suivre les règles applicables aux cyclistes. En 2023, il permet aux piétons de marcher sur un sentier polyvalent. Dans le même règlement, un article sur le stationnement réservé renvoie à un passage abrogé. [Texte de l’arrondissement](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55) · [Comparaison des deux éditions](notes/traffic.md)

## Quatre autres constats

**Trois articles sur la sécurité incendie renvoient à un article abrogé en 2012.** Les 74 renvois internes examinés dans le règlement 03-096 mènent tous à un numéro qui existe. Or, à l’article 64.45, il ne reste que la mention « Abrogé ». Les articles 64.11 (3°), 64.22 (1°) et 64.28 (1°) y renvoient encore dans la codification de septembre 2026. Ce dernier article exige expressément un système d’alarme incendie pour qu’un corridor en impasse puisse bénéficier de l’exception prévue. [Règlement sur les logements](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) · [Abrogation, art. 10](https://montreal.ca/reglements-municipaux/recherche/60d7d01efd65318b1959d2be) · [Analyse](notes/articles.md)

**La Charte de la Ville de Montréal renvoie à deux chapitres différents selon la langue.** L’article 267 de l’annexe C exempte la Ville d’une partie des droits d’immatriculation pour ses véhicules utilisés à des fins municipales. Les deux versions donnent le même plafond annuel de **800 000 $**. Pour le Code de la sécurité routière, le français cite le chapitre **C-24.1** et l’anglais, le chapitre **C-24.2**. LégisQuébec précise que le second a remplacé le premier, sous réserve de certaines exceptions. [Texte français](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) · [Texte anglais](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4?langCont=en) · [Avis de remplacement](https://www.legisquebec.gouv.qc.ca/fr/pdf/cs/C-24.1.pdf#page=1) · [Comparaison des 442 renvois](notes/charter-links.md)

**Faut-il vraiment 5 000 signatures pour obtenir une consultation publique à Anjou?** C’est le chiffre que donne le guide de la Ville. Le règlement 05-056 exige la signature de **5 % des résidents de 15 ans ou plus, jusqu’à concurrence de 5 000 signatures**. Le décret de population de 2026 donne 45 817 résidents à Anjou, enfants compris. Même en comptant tout le monde et en arrondissant vers le haut, on arrive à **2 291**. Ce calcul donne un ordre de grandeur. Le règlement se fonde sur le profil de recensement de l’arrondissement. Pour une pétition donnée, le greffe indique le nombre requis dans son avis public. [Guide municipal](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative) · [Règlement, annexe B, art. 15](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=90) · [Décret, p. 25](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/gazette/pdf_encrypte/lois_reglements/2025F/86980.pdf#page=25) · [Détail du calcul](notes/initiative.md)

**Au conseil municipal, une proposition peut échouer même avec 43 voix pour et aucune contre.** Supposons que les 65 sièges soient pourvus. Pour exercer pendant deux ans une compétence attribuée à tous les conseils d’arrondissement, le conseil municipal a besoin de 33 voix. Pour prolonger cette même période d’un mois, il lui en faut 44. Avec 43 voix pour et 22 personnes qui ne votent pas, il manque une voix. Ce même résultat suffirait à modifier la *Charte montréalaise des droits et responsabilités*, puisque seuls les votes exprimés entrent alors dans le calcul. [Règles de vote et exemple de prolongation](notes/governance.md)

## Ce que les guides de la Ville disent aux résidents

- **Laisser tourner le moteur à Outremont.** La page de la Ville indique trois minutes par heure pour une voiture à essence et omet Outremont de sa liste d’exceptions. À 15 °C, pour une voiture à essence ordinaire en stationnement, la limite y est de **dix secondes sur une période de 60 minutes**, sauf exception. [Règlement et exceptions](notes/outremont-idling.md)
- **Chauffer une chambre d’amis.** Le guide destiné aux locataires regroupe les pièces vacantes et les espaces non habitables. Une chambre inutilisée dans un logement occupé demeure habitable. À −23 °C dehors, le chauffage doit pouvoir y maintenir 21 °C. Un salon qui monte à 22 °C ne compense pas une chambre où le chauffage plafonne à 20 °C. [Guide](notes/housing-guidance.md) · [Règles de chauffage](notes/housing.md)
- **Abattre un arbre dans le Sud-Ouest.** Prenons un érable sur un terrain privé. Son tronc mesure exactement 8 cm de diamètre à hauteur de poitrine et 9 cm à hauteur de souche. La liste du guide dit « plus de 8 cm » ou « plus de 10 cm », selon la hauteur de la mesure. Les règlements incluent le seuil lui-même. Il faut donc un certificat pour abattre cet érable. [Règlements et capture datée du guide](notes/sud-ouest-tree-permits.md)
- **Déposer un projet de pétition après une élection partielle.** Le guide applique aux élections partielles d’arrondissement la même interdiction de dépôt que pour une élection générale, du 1er janvier au 15 novembre. Le règlement lie l’interdiction à la période électorale de l’arrondissement. Dans une année sans élection générale, une partielle en mars n’empêche pas à elle seule un dépôt en juillet. [Guide et conditions de dépôt](notes/petition-guidance.md)
- **Faire porter sa médaille à un chat.** La page sur le permis dit que le chat doit toujours porter sa médaille. Une autre page de la Ville exempte les chats munis d’une micropuce. Le règlement précise la condition qui manque aux deux pages. Un chat qui a son permis peut se passer de médaille **si les renseignements associés à sa micropuce permettent de vérifier son numéro de permis**. [Les deux pages et le règlement](notes/animal-guidance.md)

[Corrections proposées pour les guides](notes/conflicts-and-simplifications.md)

## Ce que contient le catalogue

Les **29 962 fiches** se répartissent en 24 950 règlements, 4 773 ordonnances et 239 résolutions. Elles donnent le titre et les dates des actes publiés sur le site de la Ville, ainsi que les liens entre les fiches. Pour savoir ce qui était en vigueur à une date précise, il faut consulter l’acte et ses modifications. [Description du jeu de données](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux) · [Analyse du catalogue](notes/catalogue.md) · [Résultats détaillés](results/)

| Dans le catalogue | Ce qu’on apprend en suivant les liens |
| --- | --- |
| Un règlement de 2021 sur une subvention au logement entrerait en vigueur le 31 décembre 2099. | La Ville dit avoir inscrit une date fictive pour publier la fiche. Selon l’avis du greffe, c’est une ordonnance du comité exécutif qui fixe la date d’entrée en vigueur. [Fiche de la Ville](https://montreal.ca/reglements-municipaux/recherche/615b392fee486000110b28d5) · [Avis du greffe](https://applicatif.ville.montreal.qc.ca/som-fr/pdf_avis/pdfav31988.pdf#page=2) |
| Sur 35 122 liens, 130 mènent à une fiche absente du fichier. | Il s’agit de 28 identifiants différents. À lui seul, un identifiant reçoit 43 liens, tous de L’Île-Bizard–Sainte-Geneviève. Quatre fiches renvoient aussi à elles-mêmes. [Liste des cas](results/catalogue-exceptions.csv) |
| 315 liens mènent à une fiche dont la date d’adoption est postérieure. | Une modification de zonage porte l’année **0202**. Le procès-verbal donne **2020**. Cette coquille explique 29 cas. Même en écartant tous les liens où figure une date antérieure à 1800, il en reste 282. [Analyse des dates](notes/chronology.md) |
| 1 003 fiches renvoient au même règlement de la circulation. | Ce sont 887 ordonnances et 116 règlements. L’une des ordonnances porte sur un seul virage à gauche, au coin des avenues Notre-Dame-de-Grâce et Royal. [Six exemples tirés du catalogue](notes/catalogue-examples.md) |

## Ce que vérifie Lean

Les neuf modèles portent sur les amendes de la circulation, les arbres, la marche au ralenti, l’arrosage, le chauffage, la sécurité incendie dans les logements, les pétitions, les votes au conseil et les animaux. Pour les arbres, Lean détermine toutes les mesures de diamètre que le guide laisse échapper. Pour le chauffage, un exemple montre comment respecter deux seuils à la fois. Dans un immeuble résidentiel entièrement vacant, un chauffage permanent adéquat qui maintient 15 °C partout peut satisfaire le minimum de 10 °C pour le bâtiment et celui de 15 °C pour le logement. À 12 °C, seul le premier est respecté. Autre exemple, à une adresse impaire, le calendrier permet d’utiliser un arroseur amovible deux soirs de suite, le 31 juillet et le 1er août, si les autres conditions sont remplies. [Questions et hypothèses par modèle](notes/proof-coverage.md) · [Chauffage](notes/housing.md) · [Arrosage](notes/water.md)

Le projet recense aussi les articles et les renvois de textes précis. Le règlement sur les logements compte 149 articles numérotés, dont huit marqués « Abrogé ». Les deux textes sur la circulation comptent 89 articles en 2001 et 96 dans la version d’arrondissement de 2023, avec 176 renvois internes en tout. Le règlement sur l’usage de l’eau potable compte 32 articles et huit renvois internes. Il abroge neuf actes antérieurs alors que sa fiche n’a qu’un lien sortant. La Charte de la Ville de Montréal compte 695 dispositions numérotées dans chacune des deux langues. Trois dispositions de l’annexe C portent la mention « Remplacé » en français et « Repealed » en anglais. L’acte modificatif a remplacé quatre articles par un seul. [Logements](notes/articles.md) · [Circulation](notes/traffic.md) · [Eau potable](notes/bylaw-inventory.md) · [Charte](notes/charter.md)

Je me suis servi de l’IA pour repérer des passages à comparer et rédiger les modèles. Lean vérifie ce qui découle de chaque règle telle qu’elle est écrite en code. Il reste possible de contester la traduction d’un alinéa, de relever une exception ou de trouver une modification plus récente. Les notes précisent l’édition et l’autorité concernées. L’analyse du catalogue s’inspire du projet [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law).

## Chercher une fiche

LaSalle et Verdun ont chacun un règlement numéro 1488. À LaSalle, il porte sur la sécurité aux abords du fleuve. À Verdun, il établit le régime de retraite du personnel municipal. L’outil fonctionne hors ligne et permet de chercher dans les titres français ou anglais, de préciser le territoire ou de saisir directement un identifiant.

```sh
# Trouver les huit fiches de Verdun qui mentionnent 1488, modifications comprises
python3 tools/lookup.py --search 1488 --territory Verdun

# Ouvrir la fiche du régime de retraite de Verdun
python3 tools/lookup.py --id 60d7d18efd6531815c59d980 --limit 2

# Afficher trois des 43 fiches qui renvoient au même identifiant absent
python3 tools/lookup.py --id 60d7ee30fd6531d8a35a5841 --limit 3
```

## Refaire les vérifications

Installez avec [elan](https://github.com/leanprover/elan) la version indiquée dans [lean-toolchain](lean-toolchain). Lancez ensuite ces commandes à partir du dossier principal du projet.

```sh
# Lancer les tests, dont la reconstruction de cinq fichiers Lean à partir des inventaires CSV
python3 -m unittest discover -s tools -p 'test_*.py'
# Vérifier le catalogue et le rapport sur les dates
python3 tools/catalogue.py --check
python3 tools/chronology.py --check
# Compiler le projet et vérifier les preuves
lake build
# Vérifier les hypothèses dont dépendent les déclarations publiques du projet
lake env lean -DwarningAsError=true tools/CheckAxioms.lean
lake env python3 tools/check_public_axioms.py .lake/build/lib/lean
```

Les deux dernières commandes signalent tout résultat public qui repose sur une preuve inachevée (`sorry`) ou sur un axiome que le projet n’autorise pas. Le théorème récapitulatif du catalogue, `summary_checked`, ne dépend d’aucun axiome. La compilation ne nécessite pas Mathlib. Si Lean est déjà installé et que la mémoire est limitée, `sh tools/check-lean.sh` vérifie un fichier à la fois. Le [manifeste des sources](notes/source-preservation.md) explique comment refaire l’extraction des quatre PDF et des deux fichiers EPUB d’origine. Il recense aussi les treize documents complémentaires.

[![Vérifications](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml/badge.svg)](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml) · [Licence du code (MIT)](LICENSE) · [Licence du catalogue (CC BY 4.0) et crédits](NOTICE.md)
