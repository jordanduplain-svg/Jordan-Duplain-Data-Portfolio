-- Base fictive d'un distributeur de pièces auto : 8 plateformes, articles, clients, commandes, stock, retours.
-- AUCUNE donnée réelle : tout est généré par ce script (setseed, donc les mêmes données à chaque exécution).
-- Exécuter en une fois dans une base PostgreSQL vide (par exemple distrib_lab).

DROP TABLE IF EXISTS retours, lignes_commande, commandes, stock, clients, articles, plateformes CASCADE;

CREATE TABLE plateformes (
    plateforme_id   SERIAL PRIMARY KEY,
    nom             TEXT NOT NULL UNIQUE,
    region          TEXT NOT NULL,
    date_ouverture  DATE NOT NULL
);

CREATE TABLE articles (
    article_id      SERIAL PRIMARY KEY,
    reference       TEXT NOT NULL UNIQUE,
    famille         TEXT NOT NULL,
    marque          TEXT NOT NULL,           -- 'Prodex' = marque propre, lancée en mai 2026
    prix_achat      NUMERIC(10, 2) NOT NULL,
    prix_vente      NUMERIC(10, 2) NOT NULL, -- prix catalogue actuel
    date_creation   DATE NOT NULL
);

CREATE TABLE clients (
    client_id       SERIAL PRIMARY KEY,
    nom             TEXT NOT NULL,
    type_client     TEXT NOT NULL CHECK (type_client IN ('Distributeur', 'Garage', 'Centre auto', 'E-commerce')),
    plateforme_id   INT NOT NULL REFERENCES plateformes(plateforme_id)  -- plateforme qui le livre
);

CREATE TABLE commandes (
    commande_id            SERIAL PRIMARY KEY,
    client_id              INT NOT NULL REFERENCES clients(client_id),
    plateforme_id          INT NOT NULL REFERENCES plateformes(plateforme_id),
    date_commande          DATE NOT NULL,
    date_livraison_prevue  DATE NOT NULL,     -- engagement J+1 (jour ouvré)
    date_livraison         DATE,              -- vide si pas encore livrée
    statut                 TEXT NOT NULL CHECK (statut IN ('livree', 'en_cours', 'annulee'))
);

CREATE TABLE lignes_commande (
    ligne_id        SERIAL PRIMARY KEY,
    commande_id     INT NOT NULL REFERENCES commandes(commande_id),
    article_id      INT NOT NULL REFERENCES articles(article_id),
    quantite        INT NOT NULL CHECK (quantite > 0),
    prix_unitaire   NUMERIC(10, 2) NOT NULL   -- prix réellement facturé
);

-- Photo du stock aujourd'hui, par plateforme et par article.
CREATE TABLE stock (
    plateforme_id   INT NOT NULL REFERENCES plateformes(plateforme_id),
    article_id      INT NOT NULL REFERENCES articles(article_id),
    quantite        INT NOT NULL,
    seuil_reappro   INT NOT NULL,
    PRIMARY KEY (plateforme_id, article_id)
);

CREATE TABLE retours (
    retour_id       SERIAL PRIMARY KEY,
    ligne_id        INT NOT NULL REFERENCES lignes_commande(ligne_id),
    date_retour     DATE NOT NULL,
    motif           TEXT NOT NULL CHECK (motif IN ('erreur_reference', 'piece_defectueuse', 'garantie', 'erreur_client'))
);

-- ---------------------------------------------------------------- données
SELECT setseed(0.42);

INSERT INTO plateformes (nom, region, date_ouverture) VALUES
    ('Saint-Priest', 'Auvergne-Rhône-Alpes',       '2006-01-02'),
    ('Villeneuve',   'Île-de-France',              '2026-11-16'),
    ('Lille',        'Hauts-de-France',            '2012-03-01'),
    ('Nantes',       'Pays de la Loire',           '2014-06-02'),
    ('Bordeaux',     'Nouvelle-Aquitaine',         '2015-09-01'),
    ('Toulouse',     'Occitanie',                  '2016-04-04'),
    ('Marseille',    'Provence-Alpes-Côte d''Azur', '2018-02-01'),
    ('Strasbourg',   'Grand Est',                  '2019-10-01');

INSERT INTO articles (reference, famille, marque, prix_achat, prix_vente, date_creation)
SELECT
    'REF-' || lpad(i::text, 5, '0'),
    (ARRAY['Freinage', 'Filtration', 'Embrayage', 'Éclairage',
           'Batterie', 'Distribution', 'Suspension', 'Échappement'])[((i - 1) % 8) + 1],
    CASE WHEN i > 108 THEN 'Prodex'
         ELSE (ARRAY['Atlas', 'Borea', 'Cirrus', 'Delta', 'Eole', 'Fenix', 'Gamma'])[1 + floor(random() * 7)::int]
    END,
    pa,
    round(pa * (CASE WHEN i > 108 THEN 1.90 ELSE 1.30 + random() * 0.30 END)::numeric, 2),
    CASE WHEN i > 108 THEN DATE '2026-05-01'
         ELSE DATE '2020-01-01' + floor(random() * 1500)::int
    END
FROM (
    SELECT i, round(((8 + random() * 140) * CASE WHEN i > 108 THEN 0.55 ELSE 1 END)::numeric, 2) AS pa
    FROM generate_series(1, 120) AS i
) AS s;

INSERT INTO clients (nom, type_client, plateforme_id)
SELECT
    'Client ' || lpad(i::text, 4, '0'),
    (ARRAY['Distributeur', 'Distributeur', 'Distributeur', 'Garage', 'Centre auto', 'E-commerce'])[1 + floor(random() * 6)::int],
    (ARRAY[1, 1, 1, 3, 4, 5, 6, 7, 8])[1 + floor(random() * 9)::int]
FROM generate_series(1, 300) AS i;

INSERT INTO commandes (client_id, plateforme_id, date_commande, date_livraison_prevue, date_livraison, statut)
SELECT
    client_id, plateforme_id, d, prevue,
    CASE WHEN statut = 'livree'
         THEN prevue + CASE WHEN r_retard < p_retard THEN 1 + floor(random() * 3)::int ELSE 0 END
    END,
    statut
FROM (
    SELECT
        x.*,
        d + CASE WHEN extract(isodow FROM d) = 5 THEN 3 ELSE 1 END AS prevue,
        CASE WHEN d >= DATE '2026-10-29' THEN 'en_cours'
             WHEN r_statut < 0.02 THEN 'annulee'
             ELSE 'livree'
        END AS statut,
        CASE WHEN plateforme_id = 4 AND d >= DATE '2026-03-01' THEN 0.16
             WHEN d >= DATE '2025-09-01' AND d < DATE '2025-11-01' THEN 0.09
             ELSE 0.03
        END AS p_retard
    FROM (
        SELECT
            b.client_id, c.plateforme_id, b.r_retard, b.r_statut,
            b.d0 - CASE extract(isodow FROM b.d0) WHEN 6 THEN 1 WHEN 7 THEN 2 ELSE 0 END AS d
        FROM (
            SELECT
                1 + floor(random() * 300)::int AS client_id,
                DATE '2025-01-01' + floor(random() * 669)::int AS d0,
                random() AS r_retard,
                random() AS r_statut
            FROM generate_series(1, 18000)
        ) AS b
        JOIN clients AS c ON c.client_id = b.client_id
    ) AS x
) AS y
ORDER BY d, client_id;

INSERT INTO lignes_commande (commande_id, article_id, quantite, prix_unitaire)
SELECT t.commande_id, t.article_id, t.quantite, a.prix_vente
FROM (
    SELECT
        s.commande_id,
        CASE WHEN s.prodex THEN 109 + floor(random() * 12)::int
             WHEN s.x > 96 THEN s.x + 4
             ELSE s.x
        END AS article_id,
        s.quantite
    FROM (
        SELECT
            c.commande_id,
            (c.date_commande >= DATE '2026-05-01' AND random() < 0.12) AS prodex,
            1 + floor(power(random(), 1.6) * 104)::int AS x,
            1 + floor(random() * 6)::int AS quantite
        FROM commandes AS c
        CROSS JOIN LATERAL generate_series(1, 1 + floor(random() * 4)::int + 0 * c.commande_id) AS g
    ) AS s
) AS t
JOIN articles AS a ON a.article_id = t.article_id
ORDER BY t.commande_id;

INSERT INTO stock (plateforme_id, article_id, quantite, seuil_reappro)
SELECT
    p.plateforme_id, a.article_id,
    CASE WHEN random() < 0.06 THEN 0 ELSE floor(random() * 80)::int END,
    10 + floor(random() * 20)::int
FROM plateformes AS p
CROSS JOIN articles AS a
ORDER BY p.plateforme_id, a.article_id;

INSERT INTO retours (ligne_id, date_retour, motif)
SELECT
    l.ligne_id,
    c.date_livraison + 2 + floor(random() * 20)::int,
    CASE WHEN c.plateforme_id = 4 AND c.date_commande >= DATE '2026-03-01' AND random() < 0.6
         THEN 'erreur_reference'
         ELSE (ARRAY['erreur_reference', 'piece_defectueuse', 'garantie', 'erreur_client'])[1 + floor(random() * 4)::int]
    END
FROM lignes_commande AS l
JOIN commandes AS c ON c.commande_id = l.commande_id
WHERE c.statut = 'livree'
  AND c.date_livraison IS NOT NULL
  AND random() < CASE WHEN c.plateforme_id = 4 AND c.date_commande >= DATE '2026-03-01' THEN 0.07 ELSE 0.025 END
ORDER BY l.ligne_id;

-- Quelques défauts de qualité, comme dans un vrai ERP.
UPDATE commandes SET date_livraison = NULL
WHERE commande_id IN (SELECT commande_id FROM commandes WHERE statut = 'livree' ORDER BY random() LIMIT 12);

UPDATE lignes_commande SET prix_unitaire = 0
WHERE ligne_id IN (SELECT ligne_id FROM lignes_commande ORDER BY random() LIMIT 8);
