-- Requêtes d'analyse sur la base distrib_lab (distributeur fictif de pièces auto)
-- Conventions : CA = commandes au statut 'livree' ; CA = quantite * prix_unitaire.
-- Pour exécuter une seule requête dans pgAdmin : la sélectionner, puis F5.

-- ============================== NIVEAUX 1 ET 2 : jointures, agrégats, CTE, case when

-- 1.1 Nombre de commandes par plateforme en 2026
select count(c.client_id) as Nb_commande, p.nom as plateforme from commandes c
left join plateformes p on c.plateforme_id = p.plateforme_id
where date_commande > '2025-12-31'
group by plateforme order by Nb_commande desc;

-- 1.2 CA par famille d'articles en 2025
select a.famille as famille, sum(lc.quantite*lc.prix_unitaire) as CA from articles a
join lignes_commande lc on a.article_id = lc.article_id
join commandes c on lc.commande_id = c.commande_id
where date_commande > '2024-12-31' and date_commande < '2026-01-01' and statut ='livree'
group by famille order by ca desc;

-- 1.3 Commandes par plateforme, y compris celles sans commande
select count(c.client_id) as Nb_commande, p.nom as plateforme from plateformes p
left join commandes c on p.plateforme_id = c.plateforme_id
group by plateforme order by Nb_commande desc;

-- 1.4 Articles jamais vendus et leur stock
select a.reference as reference, sum(s.quantite) as stock from articles a
left join lignes_commande lc on a.article_id = lc.article_id
left join stock s on a.article_id = s.article_id
where lc.commande_id is null
group by reference;

-- 1.5 Clients et CA par type de client en 2026
select cl.type_client as client, count(distinct(cl.nom)) as nb_commande, sum(lc.quantite*lc.prix_unitaire) from clients cl
join commandes c on cl.client_id = c.client_id
join lignes_commande lc on c.commande_id = lc.commande_id
where c.date_commande > '2025-12-31' and c.statut ='livree'
group by client
order by nb_commande desc;

-- 2.1 Taux de service (livré à temps) par plateforme en 2026
select p.nom as plateforme,
round(100*avg(case when (c.date_livraison <= c.date_livraison_prevue ) then 1 else 0 end), 1) as Taux_service
from commandes c
join plateformes p on c.plateforme_id = p.plateforme_id
where (statut ='livree') and date_commande > '2025-12-31'
group by  plateforme;


-- 2.2 Taux de service par mois, toute l'entreprise
select TO_CHAR(date_commande, 'YYYY-MM') AS annee_mois,
round(100*avg(case when (c.date_livraison <= c.date_livraison_prevue ) then 1 else 0 end), 1) as Taux_service
from commandes c
join plateformes p on c.plateforme_id = p.plateforme_id
where (statut ='livree') and date_commande > '2024-12-31' and date_commande < '2026-11-01'
group by annee_mois
order by annee_mois asc;

-- 2.3 Liste de réapprovisionnement de la plateforme de Saint-Priest
with vente_reappro as (
select a.reference, sum(lc.quantite) as Vendu,
case when (sum(s.quantite) < sum(s.seuil_reappro)) then 'reappro' else 'OK' end as reappro
from commandes c
left join lignes_commande lc on c.commande_id = lc.commande_id
left join stock s on s.article_id =lc.article_id
left join articles a on a.article_id = lc.article_id
left join plateformes p on s.plateforme_id = p.plateforme_id
where c.date_commande > '2026-07-31' and c.date_commande < '2026-11-01'
and p.nom ='Saint-Priest'
and c.plateforme_id = s.plateforme_id
and c.statut ='livree'
group by a.reference)
select * from vente_reappro
where reappro ='reappro'
order by vendu desc;

-- 2.4 Marge brute et taux de marge par famille, 2026
with marge as (
select a.famille, sum(lc.quantite*lc.prix_unitaire) as ca,
sum((lc.prix_unitaire-a.prix_achat)*lc.quantite) as marge_brut
from commandes c
left join lignes_commande lc on c.commande_id = lc.commande_id
left join articles a on lc.article_id = a.article_id
where c.date_commande > '2025-12-31' and  c.statut ='livree'
group by famille)
select famille, ca, marge_brut, round((100*marge_brut/ca),2) as Pourcentage from marge
order by pourcentage desc;

-- 2.5 Part de Prodex dans le CA, par mois depuis mai 2026
with prodex as (
select
TO_CHAR(c.date_commande, 'YYYY-MM') AS annee_mois,
sum(case when a.marque ='Prodex' then lc.quantite*lc.prix_unitaire else 0 end) as ca_prodex,
sum(lc.quantite*lc.prix_unitaire) as ca
from commandes c
left join lignes_commande lc on c.commande_id = lc.commande_id
left join articles a on lc.article_id = a.article_id
where c.date_commande >= '2026-05-01' and  c.statut ='livree'
group by annee_mois)
select annee_mois, ca_prodex, ca, round((100*ca_prodex/ca),2)as Part_prodex from prodex
order by annee_mois;

-- 2.6 Taux de retour par plateforme et par motif, 2026
with taux as (
select p.nom, count(p.plateforme_id) as total,
sum(case when r.motif in('garantie','piece_defectueuse','erreur_client','erreur_reference') then 1 else 0 end) as retourne,
sum (case when r.motif is null then 1 else 0 end) as livre,
sum(case when r.motif in('garantie') then 1 else 0 end) as garantie,
sum(case when r.motif in('piece_defectueuse') then 1 else 0 end) as piece_defectueuse,
sum(case when r.motif in('erreur_client') then 1 else 0 end) as erreur_client,
sum(case when r.motif in('erreur_reference') then 1 else 0 end) as erreur_reference
from commandes c
left join lignes_commande lc on c.commande_id = lc.commande_id
left join plateformes p on c.plateforme_id = p.plateforme_id
left join retours r on lc.ligne_id = r.ligne_id
where c.date_commande >= '2026-01-01' and c.statut ='livree'
group by nom)
select nom,
(retourne*100.0/(retourne+livre)) as taux_retour,
(garantie*100.0/(retourne+livre)) as garantie,
(piece_defectueuse*100.0/(retourne+livre)) as piece_defectueuse,
(erreur_client*100.0/(retourne+livre)) as erreur_client,
(erreur_reference*100.0/(retourne+livre)) as erreur_reference,
(livre)
from taux;

-- ============================== NIVEAU 3 : fonctions de fenêtre

-- 3.1 Top 3 des articles par famille (CA 2026)
with ca_ref as (
select a.famille, a.reference, sum(lc.quantite*lc.prix_unitaire) as ca from articles a
left join lignes_commande lc on a.article_id = lc.article_id
left join commandes c on lc.commande_id = c.commande_id
where c.date_commande >='2026-01-01' and c.statut ='livree'
group by a.famille,a.reference),

partition as (
select famille, reference, ca,
rank() over (partition by famille order by ca desc)as rank_ca
from ca_ref)
select * from partition
where rank_ca <=3;

-- 3.2 CA mensuel et évolution vs le même mois de l'année précédente
with ca as (
select sum(lc.quantite*lc.prix_unitaire) as ca, TO_CHAR(c.date_commande, 'YYYY-MM') AS anne_mois
from lignes_commande lc
left join commandes c on lc.commande_id = c.commande_id
where c.statut ='livree'
group by anne_mois
order by anne_mois desc),

annee_prec as (
select ca, anne_mois,
lag (ca,12) over (order by anne_mois) as anne_prec
from ca
where anne_mois > '2024-12')

select ca, anne_mois, anne_prec, round(((ca-anne_prec)*100/anne_prec),1) as evo from annee_prec
order by evo asc;

-- 3.3 Cumul du CA depuis janvier 2026, par plateforme
with cumul as (
select TO_CHAR(c.date_commande, 'YYYY-MM') AS mois, sum(lc.quantite*lc.prix_unitaire) as ca, p.nom as plateforme
from commandes c
left join lignes_commande lc on c.commande_id = lc.commande_id
left join plateformes p on c.plateforme_id = p.plateforme_id
where c.statut ='livree'
group by mois, plateforme)
select mois, ca, plateforme,
sum(ca) over(partition by plateforme order by mois)as test
from cumul
where mois >= '2026-01';

-- 3.4 Les 10 clients inactifs depuis le plus longtemps (au 31/10/2026)
select cl.nom as client, max(date_commande)as last_commande,
EXTRACT(DAY FROM (TIMESTAMP '2026-10-31 00:00:00'-MAX(date_commande) )) as Inactif from commandes c
left join clients cl on c.client_id = cl.client_id
group by cl.nom
order by last_commande asc
limit 10;

-- 3.5 Écart moyen en jours entre deux commandes, par client
with nb as (
select cl.nom as client, c.date_commande,
lag (c.date_commande) over(partition by cl.nom order by c.date_commande) as test
from commandes c
left join clients cl on c.client_id = cl.client_id
),
nb2 as (
select client, date_commande, test, (date_commande-test) as ecart from nb)
select client, avg(ecart) from nb2
group by client;
