-- Enquête : pourquoi le taux de service de Nantes décroche-t-il en 2026 ?

-- 1. Taux de service mensuel : Nantes comparée aux 7 autres plateformes
with par_mois as (
select to_char(c.date_commande, 'YYYY-MM') as mois,
       case when p.nom = 'Nantes' then 'Nantes' else 'Autres' end as groupe,
       100.0 * avg(case when c.date_livraison <= c.date_livraison_prevue then 1 else 0 end) as taux_service
from commandes c
join plateformes p on c.plateforme_id = p.plateforme_id
where c.statut = 'livree' and c.date_commande >= '2025-07-01' and c.date_commande < '2026-11-01'
group by mois, groupe)
select mois,
       round(max(taux_service) filter (where groupe = 'Nantes'), 1) as nantes,
       round(max(taux_service) filter (where groupe = 'Autres'), 1) as autres
from par_mois
group by mois
order by mois;

-- 2. Part des lignes retournées pour « erreur de référence » à Nantes, avant et depuis mars 2026
select case when c.date_commande >= '2026-03-01' then 'depuis mars 2026' else 'avant mars 2026' end as periode,
       round(100.0 * count(r.retour_id) filter (where r.motif = 'erreur_reference') / count(*), 2) as pct_erreur_reference
from commandes c
join plateformes p on c.plateforme_id = p.plateforme_id
join lignes_commande lc on c.commande_id = lc.commande_id
left join retours r on lc.ligne_id = r.ligne_id
where p.nom = 'Nantes' and c.statut = 'livree' and c.date_commande >= '2025-01-01'
group by periode;
