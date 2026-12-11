# SQL : analyse d'un distributeur de pièces auto

Un projet pour me remettre au SQL sérieusement, sur des données qui ressemblent à la vraie vie d'une entreprise de distribution : des commandes, du stock, des plateformes logistiques, des retours.

Les données sont **fictives**. Je les ai générées avec un script ([`schema_seed.sql`](schema_seed.sql)), avec quelques problèmes cachés dedans pour avoir quelque chose à trouver. Le script donne toujours les mêmes données, donc tout est reproductible.

## La base

Un distributeur avec 8 plateformes en France, environ 120 articles (freinage, batterie, embrayage…), 300 clients, 18 000 commandes de janvier 2025 à octobre 2026 et un peu plus de 45 000 lignes de commande. En mai 2026, l'entreprise lance sa propre marque, **Prodex**.

```mermaid
erDiagram
    plateformes ||--o{ commandes : expedie
    clients ||--o{ commandes : passe
    commandes ||--|{ lignes_commande : contient
    articles ||--o{ lignes_commande : vendu
    lignes_commande ||--o{ retours : retourne
    plateformes ||--o{ stock : stocke
    articles ||--o{ stock : en_stock
```

La table de faits, c'est `lignes_commande` (quantité, prix). Autour : les articles, les clients, les plateformes et les dates.

## Ce que j'ai cherché à savoir

J'ai avancé par niveaux, en partant de questions qu'un responsable logistique ou commercial pourrait vraiment poser. Toutes mes requêtes sont dans [`requetes.sql`](requetes.sql).

**Niveaux 1 et 2 : jointures, agrégats, CTE et `case when`**
- Combien de commandes par plateforme ? Quel CA par famille ?
- Quels articles n'ont jamais été vendus ? (`left join` + `is null`)
- Quel est le taux de service, c'est-à-dire la part des commandes livrées à temps ?
- Quels articles faut-il réapprovisionner à Saint-Priest ?
- Quelle marge par famille ? Quelle part du CA pour la nouvelle marque Prodex ?

![Taux de service par plateforme](images/taux_service.png)

Une plateforme sort tout de suite du lot : **Nantes**, à 86 % quand les autres sont autour de 97-98 %. J'y reviens plus bas.

![Marge par famille](images/marge_famille.png)

![Part de Prodex](images/part_prodex.png)

La marque propre pèse environ 10 % du CA dès ses premiers mois.

**Niveau 3 : fonctions de fenêtre**
- Le top 3 des articles dans chaque famille (`rank() over (partition by ...)`)
- Le CA de chaque mois comparé au même mois de l'année d'avant (`lag`)
- Le cumul du CA depuis janvier, par plateforme
- Les clients qui n'ont plus commandé depuis longtemps, et l'écart moyen entre deux commandes

![Top 3 par famille](images/top3_famille.png)

## L'enquête : que se passe-t-il à Nantes ?

C'est la partie que j'ai préférée. Un chiffre bizarre, et on remonte le fil.

![Taux de service mensuel, Nantes contre les autres](images/nantes.png)

Ce que montrent les données :
- À l'automne 2025, **tout le monde** baisse en même temps. C'est un épisode général, pas un problème propre à Nantes.
- À partir de **mars 2026**, Nantes décroche seule et ne remonte plus : de 97 % à 80 % en octobre.
- Au même moment, la part de lignes retournées pour **erreur de référence** passe de 0,6 % à 5,8 % à Nantes.

Des retards et des erreurs de référence qui augmentent ensemble, sur une seule plateforme : ça ressemble à un problème de **préparation des commandes** sur place (nouvelle équipe, réorganisation, souci de rangement…). Le SQL ne donne pas la cause, mais il dit précisément où et depuis quand regarder. Les requêtes sont dans [`enquete_nantes.sql`](enquete_nantes.sql).

## Ce que j'en retiens

- Le plus difficile, ce n'est pas la syntaxe, c'est de **bien lire la question** : « par quoi » on regroupe, quelle date, quel statut de commande compte dans le CA.
- Les jointures qui **multiplient les lignes** sans prévenir, et le `count(distinct ...)` qui va avec.
- Toujours vérifier qu'un chiffre est **plausible** avant de le croire.
- Mes requêtes ne sont pas toutes parfaites. Je les laisse telles quelles : elles montrent où j'en suis.

## Pour le refaire chez soi

1. Créer une base PostgreSQL vide (par exemple `distrib_lab`).
2. Exécuter [`schema_seed.sql`](schema_seed.sql) en une fois (pgAdmin, Query Tool, F5).
3. Lancer les requêtes de [`requetes.sql`](requetes.sql) une par une.

Outils : PostgreSQL, pgAdmin.
