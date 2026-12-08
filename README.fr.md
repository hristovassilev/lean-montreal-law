# Le droit montréalais en Lean 4

[English](README.md) · [Catalogue municipal](data/catalogue.csv) · [Résultats détaillés](results/) · [Notes et sources](notes/)

Que se passe-t-il lorsqu’un règlement renvoie à un article abrogé dont le numéro figure encore dans le texte? C’est le cas de trois dispositions du règlement montréalais sur la salubrité des logements. Ce projet permet de retrouver chaque renvoi, de vérifier sa cible et de reproduire le résultat avec Lean 4.

## Deux fourchettes d’amendes pour la même infraction

Dans la codification d’avril 2023 de Mercier–Hochelaga-Maisonneuve, une première infraction pour avoir circulé à moto sur une piste cyclable est passible, selon les [articles 78 et 89](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22), d’une amende de **100 à 200 $** ou de **30 à 50 $**. Aucun montant ne respecte les deux fourchettes. À la première récidive, seul **100 $** appartient aux deux. Le [calcul vérifié en Lean](MontrealLaw/TrafficPenaltyConflict.lean) laisse ouverte la question du tarif qu’appliquerait un tribunal.

D’autres corrections relèvent des guides publics. À Outremont, la règle générale pour une voiture à essence immobilisée est de **10 secondes par heure**, alors que le guide de la Ville indique **3 minutes** et omet cette particularité. En matière de chauffage, une chambre d’amis inutilisée dans un logement occupé demeure une pièce habitable. Dans Le Sud-Ouest, le seuil du certificat d’abattage inclut un tronc d’exactement **8 cm** de diamètre à 1,3 m du sol.

**[Consulter les exemples, les articles et les corrections proposées](notes/conflicts-and-simplifications.md)**. Le dossier présente aussi des reformulations en français pour les consultations publiques, les permis pour animaux et l’usage de l’eau.

## Six constats

| Constat | Ce que montrent les sources |
| --- | --- |
| **Trois renvois à un article abrogé en 2012** | Dans la codification de septembre 2026 du règlement 03-096, les articles 64.11, 64.22 et 64.28 citent toujours l’article 64.45. Le numéro y figure avec la mention « Abrogé ». Ce constat ne dispense personne de respecter les exigences de sécurité incendie. [Dispositions et acte d’abrogation](notes/articles.md) |
| **Deux chapitres différents pour la même exemption de 800 000 $** | À l’article 267 de l’annexe C de la charte de Montréal, les deux versions prévoient le même plafond annuel pour les droits d’immatriculation des véhicules municipaux. Le texte français renvoie au chapitre C-24.1 du Code de la sécurité routière, le texte anglais au chapitre C-24.2. [Comparaison des 442 renvois](notes/charter-links.md) |
| **5 000 signatures à Anjou?** | Le guide municipal indique 5 000. Le règlement fixe le seuil à 5 % des résidents de 15 ans et plus, jusqu’à concurrence de 5 000. Même en prenant les 45 817 résidents de tous âges du décret de population de 2026, on arrive à 2 291 en arrondissant au nombre entier supérieur. Pour une pétition précise, il faut consulter l’avis public du greffe. [Calcul et sources](notes/initiative.md) |
| **Une sanction visant les patineurs renvoie à une permission accordée aux piétons** | Dans la codification d’avril 2023 de Mercier–Hochelaga-Maisonneuve, l’article 76(2°) renvoie encore au deuxième alinéa de l’article 24. La règle applicable aux patineurs a été déplacée à l’article 24.1, et l’article 89 y renvoie explicitement. [Comparaison des deux éditions](notes/traffic.md) |
| **Une date fictive dans le catalogue** | Pour le règlement RCG 21-022 sur le logement coopératif, la fiche de la Ville précise que le 31 décembre 2099 a été inscrit uniquement pour permettre la publication en ligne. L’entrée en vigueur doit être fixée par ordonnance. [Fiche et avis du greffe](notes/catalogue-examples.md) |
| **Deux règlements portant le numéro 1488** | L’un traite de la sécurité sur les berges du Saint-Laurent à LaSalle. L’autre concerne le régime de retraite des employés municipaux de Verdun. L’arrondissement et l’identifiant du catalogue permettent de les distinguer. [Textes sources](notes/catalogue-examples.md) |

## Portée

La Ville a publié **29 962 fiches** dans l’[export du 7 décembre 2026](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux). On y trouve 24 950 règlements, 4 773 ordonnances et 239 résolutions. Les fiches contiennent **35 122 renvois** dans le champ `modifiedBylaws`. Parmi eux, 130 visent 28 identifiants absents de l’export. Cela ne prouve pas qu’un règlement manque en droit. [Voir toutes les anomalies du catalogue](results/catalogue-exceptions.csv)

La [comparaison de la charte de Montréal](notes/charter.md) couvre **695 dispositions numérotées dans chaque langue**. Les numéros suivent le même ordre, mais trois mentions « Remplacé » en français correspondent à « Repealed » en anglais. L’acte modificatif permet de retracer le remplacement des dispositions.

Le contrôle du catalogue porte sur toutes les fiches de cet export. L’analyse article par article porte sur des textes sélectionnés. La Ville indique elle-même que son jeu de données ne couvre pas l’intégralité de ses règlements. Le [README anglais](README.md) détaille la couverture de chaque analyse et les commandes de vérification. Projet indépendant inspiré de [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law). Les textes officiels et les actes d’adoption font autorité. [Sources et licences](NOTICE.md)
