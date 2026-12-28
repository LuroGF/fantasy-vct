-- Actualización parcial a partir de las plantillas facilitadas por el usuario.
-- JD Gaming y Weibo quedan pendientes de aclarar la situación de sus seis jugadores.
BEGIN;

CREATE TEMP TABLE roster_updates (
  nickname text NOT NULL,
  full_name text NOT NULL,
  vlr_id text NOT NULL UNIQUE,
  team_id uuid NOT NULL,
  new_role text NOT NULL,
  player_id uuid
) ON COMMIT DROP;

INSERT INTO roster_updates (nickname,full_name,vlr_id,team_id,new_role) VALUES
('f4ngeer','f4ngeer','21216','484663c6-c1b9-483c-bb38-a0450276938a','Flex'),
('K1ra','K1ra','46748','484663c6-c1b9-483c-bb38-a0450276938a','Flex'),
('Shr1mp','Shr1mp','25494','484663c6-c1b9-483c-bb38-a0450276938a','Flex'),
('DeLb','DeLb','10821','84c3e569-5a21-4bd8-8b35-4dddde8cf0cd','Flex'),
('Kai','Kai','37494','84c3e569-5a21-4bd8-8b35-4dddde8cf0cd','Flex'),
('Sharks','Qiu Ge','64849','cb1087de-6ae6-401c-9550-1f5ee9466592','Flex'),
('sunfloweR','Ivan Molchanov','39695','cb1087de-6ae6-401c-9550-1f5ee9466592','Flex'),
('gin','Phan Văn Gin','14254','1743ff9a-2082-4dc3-8379-6809d592f083','Centinela'),
('KillerS','Nguyễn Văn Thiện','8036','1743ff9a-2082-4dc3-8379-6809d592f083','Duelista'),
('MihLog','Tô Minh Long','36180','1743ff9a-2082-4dc3-8379-6809d592f083','Iniciador'),
('Suka','Nguyễn Văn Tiến','14209','1743ff9a-2082-4dc3-8379-6809d592f083','Controlador'),
('Autumn','Kale Dunne','872','fa251efe-7532-4564-a183-176e3a46d463','Flex'),
('xavi8k','Xavier Juan','7754','fa251efe-7532-4564-a183-176e3a46d463','Flex'),
('bang','Sean Bezerra','3880','1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed','Flex'),
('Timotino','Timothée Lavigne Dupont','29893','1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed','Flex'),
('vora','Jordan Pulwer','20140','1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed','Flex'),
('benG','Benjamin Hidalgo','38857','70d535b4-7cfd-4526-8974-d108ca8566e7','Flex'),
('David','David Olivares','12872','70d535b4-7cfd-4526-8974-d108ca8566e7','Flex'),
('raised','Paulo Victor Carvalho','40858','70d535b4-7cfd-4526-8974-d108ca8566e7','Flex'),
('Shyy','Fabian Usnayo','24007','70d535b4-7cfd-4526-8974-d108ca8566e7','Flex'),
('Kicks','Kimmie Laasner','11134','2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7','Flex');

-- Detener toda la operación si un alias o identificador corresponde a más de
-- una ficha, o si un alias existente tiene otro identificador VLR.
DO $validate$
BEGIN
  IF EXISTS (
    SELECT 1 FROM roster_updates r
    WHERE (SELECT count(*) FROM public.pro_players p
           WHERE p.vlr_id = r.vlr_id OR lower(p.nickname) = lower(r.nickname)) > 1
       OR EXISTS (SELECT 1 FROM public.pro_players p
                  WHERE lower(p.nickname) = lower(r.nickname)
                    AND p.vlr_id IS NOT NULL AND p.vlr_id <> r.vlr_id)
       OR NOT EXISTS (SELECT 1 FROM public.vct_season_teams t
                      WHERE t.season_year = 2027 AND t.team_id = r.team_id
                        AND t.confirmation_status = 'confirmed' AND t.fantasy_eligible)
  ) THEN
    RAISE EXCEPTION 'Conflicto de identidad o equipo no elegible: revisión necesaria';
  END IF;
END;
$validate$;

UPDATE roster_updates r SET player_id = p.id
FROM public.pro_players p
WHERE p.vlr_id = r.vlr_id OR lower(p.nickname) = lower(r.nickname);

INSERT INTO public.pro_players (id,nickname,full_name,role,market_value,vlr_id)
SELECT gen_random_uuid(),nickname,full_name,new_role,10000000::bigint,vlr_id
FROM roster_updates WHERE player_id IS NULL;

UPDATE roster_updates r SET player_id = p.id
FROM public.pro_players p WHERE p.vlr_id = r.vlr_id AND r.player_id IS NULL;

-- Solo cambia equipo y, si falta, el VLR ID. No toca fotos, rol, valor ni ID.
UPDATE public.pro_players p SET team_id = r.team_id, vlr_id = COALESCE(p.vlr_id,r.vlr_id)
FROM roster_updates r WHERE p.id = r.player_id;

INSERT INTO public.vct_season_players
  (season_year,player_id,team_id,roster_status,market_eligible,source_url,confirmed_at)
SELECT 2027,player_id,team_id,'active',true,'https://www.vlr.gg/player/' || vlr_id,now()
FROM roster_updates WHERE true
ON CONFLICT (season_year,player_id) DO UPDATE
SET team_id = EXCLUDED.team_id, roster_status = EXCLUDED.roster_status,
    market_eligible = EXCLUDED.market_eligible, source_url = EXCLUDED.source_url,
    confirmed_at = EXCLUDED.confirmed_at;

DO $check$
BEGIN
  IF (SELECT count(*) FROM roster_updates WHERE player_id IS NOT NULL) <> 21
     OR EXISTS (SELECT 1 FROM roster_updates r JOIN public.pro_players p ON p.id=r.player_id
                WHERE p.team_id IS DISTINCT FROM r.team_id OR p.vlr_id IS DISTINCT FROM r.vlr_id)
  THEN RAISE EXCEPTION 'La comprobación de las plantillas no ha terminado correctamente'; END IF;
END;
$check$;

SELECT t.name AS team, count(*) AS players_added_or_reactivated,
       string_agg(p.nickname, ', ' ORDER BY lower(p.nickname)) AS players
FROM roster_updates r JOIN public.pro_players p ON p.id=r.player_id
JOIN public.pro_teams t ON t.id=r.team_id
GROUP BY t.name ORDER BY t.name;

COMMIT;
