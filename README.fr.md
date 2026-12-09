# Règlements de Montréal : audit du catalogue et modélisation de dispositions en Lean

[English](README.md) · [Catalogue municipal](data/catalogue.csv) · [Résultats détaillés](results/) · [Notes et sources](notes/)

Le catalogue municipal contient **29 962 fiches et 35 122 renvois**. Python extrait les données et Lean vérifie des propriétés de cet inventaire. Des modèles distincts traduisent certaines dispositions sur la circulation, le chauffage, la sécurité incendie, les arbres, l’arrosage, les pétitions et les votes du conseil en conditions précises. **Le projet n’a établi aucune contradiction entre des obligations juridiques contraignantes.**

L’examen des sources et la préparation des modèles ont bénéficié de l’aide de l’IA. La portée d’un résultat dépend du texte daté, de sa traduction en règles et de l’énoncé vérifié. Par exemple, dans Le Sud-Ouest, deux règlements concordent sur le diamètre qui déclenche l’obligation d’obtenir un certificat. Pour un arbre autre qu’un frêne, avec des diamètres de **8 cm à 1,3 m du sol** et de **9 cm à 15 cm du sol**, le critère de taille du guide omet un cas visé. Lean détermine exactement quelles mesures donnent lieu à cet écart. [Textes et démonstration](notes/sud-ouest-tree-permits.md)

Deux seuils différents peuvent aussi s’appliquer simultanément. Dans le cas modélisé d’un bâtiment résidentiel entièrement vacant, une installation permanente en bon état, capable d’atteindre 21 °C et maintenant 15 °C partout en tout temps, respecte les deux seuils de chauffage. À 12 °C, seul le seuil le plus bas est respecté. [Articles et démonstration](notes/housing.md)

## Quelle amende pour un motocycliste sur une piste cyclable?

Dans la codification d’avril 2023 de Mercier–Hochelaga-Maisonneuve, considérons un particulier qui circule à moto à essence sur une piste cyclable visée par l’article 24, sans exemption. Pour une première infraction, l’article 78(2°) prévoit **100 à 200 $** et l’article 89, **30 à 50 $**. Si une seule amende doit respecter les deux fourchettes, aucun montant ne convient. Si une seule disposition s’applique, **100 $** respecte l’article 78 et **30 $** respecte l’article 89. À la première récidive, **100 $** appartient aux deux fourchettes. La détermination de la disposition applicable demeure ouverte. [Texte de l’arrondissement, p. 9 et 22–23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22) · [Montants extraits](results/traffic-tariffs.csv) · [Démonstrations en Lean](MontrealLaw/TrafficPenaltyConflict.lean)

D’autres corrections relèvent des guides publics. À Outremont, la règle générale pour une voiture à essence immobilisée est de **10 secondes par heure**, alors que le guide de la Ville indique **3 minutes** et omet cette particularité. En matière de chauffage, une chambre d’amis inutilisée dans un logement occupé demeure une pièce habitable. Dans Le Sud-Ouest, le seuil du certificat d’abattage inclut un tronc d’exactement **8 cm** de diamètre à 1,3 m du sol.

**[Consulter les exemples, les articles et les corrections proposées](notes/conflicts-and-simplifications.md)**. Le dossier présente aussi des reformulations en français pour les consultations publiques, les permis pour animaux et l’usage de l’eau.

## Huit constats

| Constat | Ce que montrent les sources |
| --- | --- |
| **Trois renvois à un article abrogé en 2012** | Dans la codification de septembre 2026 du règlement 03-096, les articles 64.11, 64.22 et 64.28 citent toujours l’article 64.45. Le numéro y figure avec la mention « Abrogé ». Ce constat ne dispense personne de respecter les exigences de sécurité incendie. [Dispositions et acte d’abrogation](notes/articles.md) |
| **Deux chapitres différents pour la même exemption de 800 000 $** | À l’article 267 de l’annexe C de la charte de Montréal, les deux versions prévoient le même plafond annuel pour les droits d’immatriculation des véhicules municipaux. Le texte français renvoie au chapitre C-24.1 du Code de la sécurité routière, le texte anglais au chapitre C-24.2. [Comparaison des 442 renvois](notes/charter-links.md) |
| **5 000 signatures à Anjou?** | Le guide municipal indique 5 000. Le règlement fixe le seuil à 5 % des résidents de 15 ans et plus, jusqu’à concurrence de 5 000. Même en prenant les 45 817 résidents de tous âges du décret de population de 2026, on arrive à 2 291 en arrondissant au nombre entier supérieur. Pour une pétition précise, il faut consulter l’avis public du greffe. [Calcul et sources](notes/initiative.md) |
| **Une sanction visant les patineurs renvoie à une permission accordée aux piétons** | Dans la codification d’avril 2023 de Mercier–Hochelaga-Maisonneuve, l’article 76(2°) renvoie encore au deuxième alinéa de l’article 24. La règle applicable aux patineurs a été déplacée à l’article 24.1, et l’article 89 y renvoie explicitement. [Comparaison des deux éditions](notes/traffic.md) |
| **Une date fictive dans le catalogue** | Pour le règlement RCG 21-022 sur le logement coopératif, la fiche de la Ville précise que le 31 décembre 2099 a été inscrit uniquement pour permettre la publication en ligne. L’entrée en vigueur doit être fixée par ordonnance. [Fiche et avis du greffe](notes/catalogue-examples.md) |
| **43 renvois sur 130 aboutissent au même identifiant absent** | Les 43 proviennent de L’Île-Bizard–Sainte-Geneviève. Au total, les 130 renvois sans cible dans l’export concernent 28 identifiants. [Cas documenté](notes/catalogue.md) |
| **1 003 fiches renvoient au règlement de circulation C-4.1** | On compte 887 ordonnances et 116 règlements. Une ordonnance ne porte que sur un virage à gauche. [Exemples](notes/catalogue-examples.md) |
| **Un vote de 43 voix contre zéro peut échouer** | Avec les 65 postes pourvus, exercer une compétence des arrondissements pendant 25 mois exige 44 voix. Modifier la charte montréalaise des droits obéit à une autre règle, fondée sur les voix exprimées. [Articles et calcul](notes/governance.md) |

Les dates du catalogue demandent aussi une vérification. Sur 315 renvois dont la cible a une date d’adoption postérieure, **282** subsistent après exclusion des paires touchant une fiche dont l’année inscrite est antérieure à 1800. Une date saisie **0202** au lieu de **2020** explique 29 des 33 écarts ainsi écartés. [Analyse des dates](notes/chronology.md) · [Deux règlements portant le même numéro 1488](notes/catalogue-examples.md)

## Portée

La Ville a publié **29 962 fiches** dans l’[export du 7 décembre 2026](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux). On y trouve 24 950 règlements, 4 773 ordonnances et 239 résolutions. Les fiches contiennent **35 122 renvois** dans le champ `modifiedBylaws`. Parmi eux, 130 visent 28 identifiants absents de l’export. Cela ne prouve pas qu’un règlement manque en droit. [Voir toutes les anomalies du catalogue](results/catalogue-exceptions.csv)

La [comparaison de la charte de Montréal](notes/charter.md) couvre **695 dispositions numérotées dans chaque langue**. Les numéros suivent le même ordre, mais trois mentions « Remplacé » en français correspondent à « Repealed » en anglais. L’acte modificatif permet de retracer le remplacement des dispositions.

Le contrôle du catalogue porte sur toutes les fiches de cet export. L’analyse article par article porte sur des textes sélectionnés. La Ville indique elle-même que son jeu de données ne couvre pas l’intégralité de ses règlements. Le [manifeste des sources et les instructions de vérification](notes/source-preservation.md) recensent les éditions utilisées. Le [README anglais](README.md) détaille la couverture de chaque analyse et les commandes de vérification. Projet indépendant inspiré de [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law). Les textes officiels et les actes d’adoption font autorité. [Sources et licences](NOTICE.md)
