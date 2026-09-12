# Analyse d'une cohorte de patients — Maladie à corps de Lewy

Analyse exploratoire réalisée en soutien à la préparation d'une thèse de médecine, sur une cohorte de 110 patients suivis pour une maladie à corps de Lewy.

L'objectif était de transformer un tableau clinique brut de plus de 200 variables en réponses lisibles à des questions médicales précises, puis de préparer un jeu de données propre pour une restitution Power BI.

## Questions traitées

- Quel est le mode d'entrée dans la maladie le plus fréquent ?
- Répartition de la cohorte en trois groupes d'âge (moins de 65 ans, 65 à 75 ans, plus de 75 ans)
- Dans quelle tranche d'âge les symptômes prodromaux sont-ils les plus fréquents ?
- Dans quelle tranche d'âge les troubles du comportement en sommeil paradoxal (TCSP) sont-ils les plus fréquents ?
- Corrélation entre l'âge et le délai d'apparition du syndrome extrapyramidal
- Corrélation entre l'âge et le délai d'apparition des symptômes cognitifs
- Corrélation entre l'âge et le délai d'apparition des symptômes psychiatriques
- Corrélation entre l'âge et le délai d'apparition des fluctuations
- Fréquence des troubles oculomoteurs sur l'ensemble de la cohorte
- Quelle tranche d'âge manifeste le plus fréquemment des idées délirantes ?
- Fréquence des troubles psychiatriques et des symptômes moteurs par tranche d'âge

## Démarche

1. **Préparation** : nettoyage du tableau source, normalisation des modalités saisies en texte libre, typage des dates et calcul des délais entre le début des symptômes et l'apparition de chaque syndrome.
2. **Segmentation** : découpage de la cohorte en tranches d'âge (`pandas.cut`) pour permettre les comparaisons entre groupes.
3. **Analyse** : fréquences et tableaux croisés (`value_counts`), corrélations entre l'âge et les délais d'apparition (`corr`).
4. **Restitution** : un notebook par question, puis préparation d'un fichier à plat destiné à Power BI.

## Stack

`Python`, `pandas`, `numpy`, `plotly.express`, `matplotlib`, Jupyter Notebook.

## Données

**Les données ne sont pas diffusées dans ce dépôt.** Il s'agit de données de santé, qui ne sont ni publiques ni les miennes. Les notebooks attendent les fichiers dans un dossier `data/` absent volontairement, et ne peuvent donc pas être exécutés tels quels : ils sont ici pour montrer la démarche et le code, pas pour être rejoués.

Les sorties conservées dans les notebooks ne contiennent aucune donnée identifiante.

## Contenu

```
Aicha_These/
├── README.md
└── notebooks/
    ├── 0_Préparation_data.ipynb
    ├── 1_Mode d'entrée de la maladie le plus fréquent.ipynb
    ├── 2_Groupe d'age.ipynb
    ├── 3_Symptome Prodormaux.ipynb
    ├── 4_Symptome TCSP.ipynb
    ├── 5_Corrélation Delai Syndrome Extrapyramidal.ipynb
    ├── 6_Corrélation Delai Syndrome Cognitifs.ipynb
    ├── 7_Corrélation Delai Flutuation.ipynb
    ├── 8_Frequence des troubles occulumoteurs par tranche d'age.ipynb
    ├── 9_Frequence des idee delirantes par tranche d'age.ipynb
    ├── 10_Frequence des troubles psychatrique par tranche d'age.ipynb
    ├── 11_% patient psychatrique.ipynb
    ├── 12%patient symptome moteur.ipynb
    └── preparation power_BI.ipynb
```
