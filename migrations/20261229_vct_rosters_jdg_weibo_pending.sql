-- Los nueve jugadores se vinculan a sus equipos pero no se publican en el
-- mercado mientras no se conozca la situación de las plantillas de seis.
-- No modifica a BerLIN, crownfisher ni BABYBAY, ya activos con anterioridad.
BEGIN;

CREATE TEMP TABLE pending_roster_updates (
  nickname text NOT NULL,
  full_name text NOT NULL,
  vlr_id text NOT NULL UNIQUE,
  team_id uuid NOT NULL,
  player_id uuid
) ON COMMIT DROP;

INSERT INTO pending_roster_updates (nickname,full_name,vlr_id,team_id) VALUES
('glacier','Liang Zhekai','49973','f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3'),
('jkuro','jkuro','3519','f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3'),
('Yuicaw','Yuicaw','11218','f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3'),
('zhe','zhe','49476','f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3'),
('Erv','Erv','55085','fa0fd2f8-2af6-45b4-b09b-3d00138be00d'),
('Lysoar','Lysoar','37489','fa0fd2f8-2af6-45b4-b09b-3d00138be00d'),
('Razziss','Timur Taisaev','22291','fa0fd2f8-2af6-45b4-b09b-3d00138be00d'),
('Satoshi','Satoshi','46532','fa0fd2f8-2af6-45b4-b09b-3d00138be00d'),
('Yoyo','Xu Youxiang','11843','fa0fd2f8-2af6-45b4-b09b-3d00138be00d');

DO $validate$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pending_roster_updates r
    WHERE (SELECT count(*) FROM public.pro_players p
           WHERE p.vlr_id = r.vlr_id OR lower(p.nickname) = lower(r.nickname)) > 1
       OR EXISTS (SELECT 1 FROM public.pro_players p
                  WHERE lower(p.nickname) = lower(r.nickname)
                    AND p.vlr_id IS NOT NULL AND p.vlr_id <> r.vlr_id)
       OR NOT EXISTS (SELECT 1 FROM public.vct_season_teams t
                      WHERE t.season_year = 2027 AND t.team_id = r.team_id
                        AND t.confirmation_status = 'confirmed' AND t.fantasy_eligible)
  ) THEN RAISE EXCEPTION 'Conflicto de identidad o equipo no elegible: revisión necesaria'; END IF;
END;
$validate$;

UPDATE pending_roster_updates r SET player_id = p.id
FROM public.pro_players p
WHERE p.vlr_id = r.vlr_id OR lower(p.nickname) = lower(r.nickname);

DO $protect_active$
BEGIN
  IF EXISTS (SELECT 1 FROM pending_roster_updates r
             JOIN public.vct_season_players s ON s.player_id = r.player_id
             WHERE s.season_year = 2027 AND s.market_eligible = true) THEN
    RAISE EXCEPTION 'Un jugador ya está activo en el mercado; revisar antes de continuar';
  END IF;
END;
$protect_active$;

INSERT INTO public.pro_players (id,nickname,full_name,role,market_value,vlr_id)
SELECT gen_random_uuid(),nickname,full_name,'Flex',10000000::bigint,vlr_id
FROM pending_roster_updates WHERE player_id IS NULL;

UPDATE pending_roster_updates r SET player_id = p.id
FROM public.pro_players p WHERE p.vlr_id = r.vlr_id AND r.player_id IS NULL;

UPDATE public.pro_players p SET team_id = r.team_id, vlr_id = COALESCE(p.vlr_id,r.vlr_id)
FROM pending_roster_updates r WHERE p.id = r.player_id;

INSERT INTO public.vct_season_players
  (season_year,player_id,team_id,roster_status,market_eligible,source_url,confirmed_at)
SELECT 2027,player_id,team_id,'inactive',false,'https://www.vlr.gg/player/' || vlr_id,NULL
FROM pending_roster_updates WHERE true
ON CONFLICT (season_year,player_id) DO UPDATE
SET team_id = EXCLUDED.team_id, roster_status = EXCLUDED.roster_status,
    market_eligible = EXCLUDED.market_eligible, source_url = EXCLUDED.source_url,
    confirmed_at = EXCLUDED.confirmed_at;

DO $check$
BEGIN
  IF (SELECT count(*) FROM pending_roster_updates WHERE player_id IS NOT NULL) <> 9
     OR EXISTS (SELECT 1 FROM pending_roster_updates r JOIN public.pro_players p ON p.id=r.player_id
                WHERE p.team_id IS DISTINCT FROM r.team_id OR p.vlr_id IS DISTINCT FROM r.vlr_id)
  THEN RAISE EXCEPTION 'La comprobación de las plantillas no ha terminado correctamente'; END IF;
END;
$check$;

COMMIT;
