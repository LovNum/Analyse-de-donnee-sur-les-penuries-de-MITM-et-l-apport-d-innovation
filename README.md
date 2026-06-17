# Méthodologie des analyses statistiques

## Objet du projet

Ce dépôt contient les données, scripts et traitements statistiques réalisés dans le cadre du mémoire :

> **Le médicament en France : entre logique marchande et intérêt général. Une souveraineté sanitaire des médicaments à intérêt thérapeutique majeur (MITM).**

Les analyses ont pour objectif de :

* caractériser certaines propriétés du marché des médicaments à intérêt thérapeutique majeur (MITM) ;
* étudier les pénuries et tensions d'approvisionnement ;
* analyser certaines caractéristiques de l'innovation pharmaceutique au travers des indicateurs de Service Médical Rendu (SMR) et d'Amélioration du Service Médical Rendu (ASMR) ;
* apporter des éléments empiriques à la réflexion sur la souveraineté sanitaire et les difficultés d'approvisionnement en médicaments.

Les analyses réalisées sont essentiellement **descriptives et exploratoires**. Elles ont vocation à alimenter l'argumentation économique développée dans le mémoire et ne constituent ni des modèles prédictifs ni des démonstrations de causalité.

---

## Sources des données

### ANSM (Agence nationale de sécurité du médicament et des produits de santé)

Les données de l'ANSM sont utilisées pour :

* les médicaments en rupture de stock ;
* les médicaments en tension d'approvisionnement ;
* le répertoire des médicaments génériques ;
* certaines informations relatives aux médicaments à intérêt thérapeutique majeur (MITM).

Les fichiers sont téléchargés depuis le site de l'ANSM puis placés dans le dossier `Data/`.

Pour la liste des médicaments en rupture ou sous tension d'approvisionnement, les données sont disponibles à l'adresse suivante :

https://ansm.sante.fr/disponibilites-des-produits-de-sante/medicaments

Cette liste est mise à jour régulièrement et fonctionne sur une année glissante. Les résultats obtenus correspondent donc à l'état de la base au moment du téléchargement.

Pour le répertoire des médicaments génériques, les données sont disponibles à l'adresse suivante :

https://ansm.sante.fr/documents/reference/repertoire-des-medicaments-generiques

Il est important d'utiliser une version récente de ce répertoire, car de nouveaux médicaments peuvent être ajoutés.

Les fichiers au format PDF n'ont pas besoin d'être convertis. En revanche, les fichiers au format XLS doivent être convertis en CSV afin d'être correctement exploités par les scripts.

Après téléchargement, le nom du fichier doit être renseigné directement dans le script concerné.

### Data.gouv.fr

Les données relatives au :

* Service Médical Rendu (SMR) ;
* Amélioration du Service Médical Rendu (ASMR) ;

proviennent des jeux de données publics diffusés sur la plateforme data.gouv.fr.

### Sources complémentaires relatives aux prix français et américains

Les données de prix ont été ajoutées manuellement dans la base de données enrichie.

Les prix français ont été renseignés manuellement à partir des informations disponibles publiquement.

Les prix américains ont également été renseignés manuellement à partir de sources documentaires publiques et vérifiées :

* Drugs.com ;
* GoodRx ;
* CMS (Centers for Medicare & Medicaid Services) via le référentiel NADAC.

Les montants américains convertis en euros utilisent le taux de change du **10 mai 2026** :

> 1 USD = 0,85 EUR

Lorsqu'aucune information publique et vérifiable n'était disponible, la valeur a été considérée comme indisponible (`NaN`).

Aucune automatisation n'a été utilisée pour l'ajout des prix français ou américains.

---

## Construction des bases de données

La constitution des bases de données a nécessité des opérations manuelles et automatisées.

### Étapes réalisées manuellement

* téléchargement des jeux de données publics ;
* conversion des fichiers XLS en CSV lorsque cela était nécessaire ;
* vérification de la cohérence des données ;
* sélection des fichiers pertinents ;
* renseignement manuel des prix français ;
* renseignement manuel des prix américains ;
* contrôle des données enrichies ;
* vérification des résultats produits par les scripts.

### Étapes automatisées

Des scripts Python et R ont été développés afin de :

* filtrer les observations pertinentes ;
* créer de nouvelles variables ;
* identifier l'appartenance à un groupe générique ;
* récupérer certaines informations disponibles sur les pages de l'ANSM, notamment la date de début de situation et le laboratoire exploitant ;
* nettoyer et harmoniser les formats de données ;
* produire des tableaux statistiques ;
* calculer des proportions ;
* générer des représentations graphiques.

L'ensemble des résultats produits par les traitements automatisés a fait l'objet d'une vérification manuelle avant leur utilisation dans le mémoire.

---

## Organisation des fichiers

Le dossier `Data/` contient les fichiers téléchargés depuis les sources publiques, ainsi que les bases produites ou enrichies pour les analyses.

Un fichier `Data.txt` peut également être utilisé comme note de travail afin de rappeler :

* les sources de téléchargement ;
* les opérations de préparation nécessaires ;
* les conversions de formats à effectuer ;
* les conventions de nommage attendues par les scripts.

---

## Organisation des scripts

### `construction_base_penuries.py`

Constitution et enrichissement de la base des médicaments en rupture ou sous tension d'approvisionnement.

Fonctions principales :

* extraction des données ANSM ;
* enrichissement de la base ;
* récupération automatisée d'informations complémentaires ;
* génération de la base finale de travail.

### `Analyse_pénurie.R`

Production des analyses descriptives relatives aux MITM et aux pénuries :

* statistiques descriptives ;
* tableaux de fréquences ;
* calculs de proportions ;
* analyses temporelles ;
* représentations graphiques.

### `Analyse_service_rendu.R`

Étude des données SMR et ASMR :

* analyses descriptives ;
* évolution temporelle des indicateurs ;
* comparaisons entre groupes de médicaments ;
* analyses de corrélation exploratoires.

---

## Méthodes statistiques mobilisées

Les traitements ont été réalisés principalement sous les langages **Python** et **R**.

Les analyses mobilisent notamment :

* statistiques descriptives ;
* distributions de fréquences ;
* calculs de proportions ;
* analyses temporelles ;
* analyses de corrélation ;
* visualisations graphiques, notamment camemberts, histogrammes, diagrammes en barres et graphiques d'évolution.

Les résultats mettent notamment en évidence l'hétérogénéité des MITM, la présence importante de médicaments anciens ainsi que certaines dynamiques susceptibles de contribuer aux difficultés d'approvisionnement.

---

## Utilisation de l'intelligence artificielle

L'intelligence artificielle générative a été utilisée de manière ponctuelle dans une logique d'assistance au développement informatique (*vibecoding*).

Son utilisation a porté principalement sur :

* certaines portions de code ;
* l'automatisation de tâches répétitives ;
* le débogage ;
* certaines mises en forme graphiques.

Les analyses, interprétations et conclusions du mémoire ont été réalisées par l'auteur.

L'ensemble des données, traitements et résultats a fait l'objet d'une vérification manuelle.

Par souci de transparence et de reproductibilité, les portions de code ayant bénéficié d'une assistance par intelligence artificielle sont explicitement signalées dans les scripts par des commentaires.

---

## Reproductibilité

L'objectif de ce dépôt est de permettre la traçabilité, la transparence et la reproductibilité des analyses quantitatives mobilisées dans le mémoire.
