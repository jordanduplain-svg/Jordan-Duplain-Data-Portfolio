# SQL : analyse d'un distributeur de pièces auto

Un projet pour pratiquer le SQL (PostgreSQL, pgAdmin) sur des données qui ressemblent à celles d'une entreprise de distribution : des commandes, du stock, des plateformes logistiques, des retours.

Les données sont **fictives** : elles sont générées par le script [`schema_seed.sql`](schema_seed.sql), qui donne toujours les mêmes données.

## La base

Un distributeur avec 8 plateformes en France, environ 120 articles, 300 clients, 18 000 commandes de janvier 2025 à octobre 2026 et un peu plus de 45 000 lignes de commande. En mai 2026, l'entreprise lance sa propre marque, Prodex.

Tables : `plateformes`, `articles`, `clients`, `commandes`, `lignes_commande`, `stock`, `retours`.

## Ce que j'ai fait

Mes requêtes sont dans [`requetes.sql`](requetes.sql), par niveau.

**Niveaux 1 et 2 : jointures, agrégats, CTE et `case when`**
- Nombre de commandes par plateforme, CA par famille
- Articles jamais vendus (`left join` + `is null`)
- Taux de service (commandes livrées à temps) par plateforme et par mois
- Liste de réapprovisionnement d'une plateforme
- Marge par famille, part de la marque Prodex dans le CA
- Taux de retour par plateforme et par motif

**Niveau 3 : fonctions de fenêtre**
- Top 3 des articles par famille (`rank() over (partition by ...)`)
- CA mensuel comparé au même mois de l'année précédente (`lag`)
- Cumul du CA par plateforme
- Clients inactifs et écart moyen entre deux commandes

Une chose ressort du taux de service : la plateforme de **Nantes** est à 86 % en 2026, quand les autres sont autour de 97-98 %.

## Ce que j'en retiens

- Le plus difficile, c'est de bien lire la question : par quoi on regroupe, quelle date, quel statut de commande compte dans le CA.
- Les jointures peuvent multiplier les lignes sans prévenir.
- Toujours vérifier qu'un chiffre est plausible avant de le croire.

## Pour le refaire

1. Créer une base PostgreSQL vide (par exemple `distrib_lab`).
2. Exécuter `schema_seed.sql` en une fois.
3. Lancer les requêtes de `requetes.sql` une par une.
