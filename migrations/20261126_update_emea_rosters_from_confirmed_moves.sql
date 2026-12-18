-- VCT EMEA 2027: actualización de plantillas comunicada el 26/11/2026.
--
-- Alcance:
--   * BBL: Lar0k, Loita, Rosé, ComeBack y oroni.
--   * FUT: yetujey, aspas, batujnax, hezacoil y Wo0t.
--   * Vitality: Chronicle, Jamppi, PROFEK, Sayonara y jawgemo.
--   * Liquid: kamo, nAts, GSR y Kachoww (quinta plaza pendiente).
--   * Karmine Corp permanece sin cambios.
--
-- Aurora Gaming y Barça eSports quedan expresamente fuera de esta migración.

BEGIN;

-- Corrige el alias local provisional sin reemplazar el registro, para conservar
-- estadísticas, plantillas fantasy y cualquier relación ya existente.
UPDATE public.pro_players
SET nickname = 'GSR'
WHERE vlr_id = '50813';

-- Alta idempotente de los cuatro jugadores que aún no estaban en el catálogo.
WITH new_players(id, nickname, full_name, role, market_value, vlr_id) AS (
  VALUES
    (
      'b1e5cc39-af57-465f-9772-047cefad6fbc'::uuid,
      'ComeBack',
      'Berkcan Şentürk',
      'Duelista',
      10000000::bigint,
      '40591'
    ),
    (
      '4b7f9bc4-405d-49bf-b2d9-2f14f1883966'::uuid,
      'oroni',
      'Ömer Açar',
      'Flex',
      10000000::bigint,
      '52965'
    ),
    (
      '1ccc6609-44b6-4634-9cda-dc255e82cd86'::uuid,
      'batujnax',
      'Mehmet Batu Özaslan',
      'Iniciador',
      10000000::bigint,
      '18615'
    ),
    (
      'c214b54c-97e9-4b1c-9080-22c061b24502'::uuid,
      'hezacoil',
      'Berkay Doğar',
      'Controlador',
      10000000::bigint,
      '55694'
    )
)
INSERT INTO public.pro_players (
  id,
  nickname,
  full_name,
  role,
  market_value,
  vlr_id
)
SELECT
  new_player.id,
  new_player.nickname,
  new_player.full_name,
  new_player.role,
  new_player.market_value,
  new_player.vlr_id
FROM new_players AS new_player
WHERE NOT EXISTS (
  SELECT 1
  FROM public.pro_players AS existing_player
  WHERE existing_player.vlr_id = new_player.vlr_id
     OR lower(existing_player.nickname) = lower(new_player.nickname)
);

-- Resolvemos por VLR ID para que la migración siga siendo segura si alguno de
-- los jugadores nuevos ya se hubiera añadido manualmente con otro UUID.
CREATE TEMP TABLE _emea_roster_20261126 (
  vlr_id text PRIMARY KEY,
  expected_nickname text NOT NULL,
  team_id uuid NOT NULL,
  forced_role text
) ON COMMIT DROP;

INSERT INTO _emea_roster_20261126 (vlr_id, expected_nickname, team_id, forced_role)
VALUES
  -- BBL Esports (5)
  ('31305', 'Lar0k',    'ef2e67a0-bec3-41f9-b981-f18272603226', NULL),
  ('24344', 'Loita',    'ef2e67a0-bec3-41f9-b981-f18272603226', NULL),
  ('5565',  'Rosé',     'ef2e67a0-bec3-41f9-b981-f18272603226', NULL),
  ('40591', 'ComeBack', 'ef2e67a0-bec3-41f9-b981-f18272603226', 'Duelista'),
  ('52965', 'oroni',    'ef2e67a0-bec3-41f9-b981-f18272603226', 'Flex'),

  -- FUT Esports (5)
  ('8369',  'yetujey',  '9473e57a-92d0-4888-9df7-a1f87f727c4e', NULL),
  ('8480',  'aspas',    '9473e57a-92d0-4888-9df7-a1f87f727c4e', 'Duelista'),
  ('18615', 'batujnax', '9473e57a-92d0-4888-9df7-a1f87f727c4e', 'Iniciador'),
  ('55694', 'hezacoil', '9473e57a-92d0-4888-9df7-a1f87f727c4e', 'Controlador'),
  ('21328', 'Wo0t',     '9473e57a-92d0-4888-9df7-a1f87f727c4e', NULL),

  -- Team Vitality (5)
  ('458',   'Chronicle','85194529-a796-47cf-a133-75f469de67dc', NULL),
  ('9780',  'Jamppi',   '85194529-a796-47cf-a133-75f469de67dc', 'Flex'),
  ('5554',  'PROFEK',   '85194529-a796-47cf-a133-75f469de67dc', NULL),
  ('33902', 'Sayonara', '85194529-a796-47cf-a133-75f469de67dc', 'Iniciador'),
  ('3993',  'jawgemo',  '85194529-a796-47cf-a133-75f469de67dc', 'Duelista'),

  -- Team Liquid (4; quinta plaza pendiente)
  ('14681', 'kamo',     '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7', NULL),
  ('457',   'nAts',     '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7', NULL),
  ('50813', 'GSR',      '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7', 'Flex'),
  ('58496', 'Kachoww',  '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7', 'Duelista');

DO $validate_roster_sources$
DECLARE
  unresolved_players integer;
BEGIN
  SELECT count(*)
  INTO unresolved_players
  FROM _emea_roster_20261126 AS roster
  LEFT JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  WHERE player.id IS NULL;

  IF unresolved_players <> 0 THEN
    RAISE EXCEPTION '% roster players could not be resolved by VLR ID', unresolved_players;
  END IF;
END;
$validate_roster_sources$;

-- Los jugadores anteriores que ya no figuran en estos cuatro clubes quedan sin
-- equipo y fuera del mercado. KC no forma parte del conjunto afectado.
UPDATE public.pro_players AS player
SET team_id = NULL
WHERE player.team_id IN (
    'ef2e67a0-bec3-41f9-b981-f18272603226'::uuid,
    '9473e57a-92d0-4888-9df7-a1f87f727c4e'::uuid,
    '85194529-a796-47cf-a133-75f469de67dc'::uuid,
    '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7'::uuid
  )
  AND NOT EXISTS (
    SELECT 1
    FROM _emea_roster_20261126 AS roster
    WHERE roster.vlr_id = player.vlr_id
  );

UPDATE public.pro_players AS player
SET team_id = roster.team_id,
    nickname = roster.expected_nickname,
    role = COALESCE(roster.forced_role, player.role)
FROM _emea_roster_20261126 AS roster
WHERE player.vlr_id = roster.vlr_id;

-- Desactiva las filas de temporada anteriores de los clubes afectados y vuelve
-- a activar exclusivamente la plantilla de esta actualización.
UPDATE public.vct_season_players
SET roster_status = 'inactive',
    market_eligible = false,
    confirmed_at = NULL
WHERE season_year = 2027
  AND (
    team_id IN (
      'ef2e67a0-bec3-41f9-b981-f18272603226'::uuid,
      '9473e57a-92d0-4888-9df7-a1f87f727c4e'::uuid,
      '85194529-a796-47cf-a133-75f469de67dc'::uuid,
      '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7'::uuid
    )
    OR player_id IN (
      SELECT player.id
      FROM public.pro_players AS player
      JOIN _emea_roster_20261126 AS roster ON roster.vlr_id = player.vlr_id
    )
  );

INSERT INTO public.vct_season_players (
  season_year,
  player_id,
  team_id,
  roster_status,
  market_eligible,
  source_url,
  confirmed_at
)
SELECT
  2027,
  player.id,
  roster.team_id,
  'active',
  true,
  'https://www.vlr.gg/player/' || roster.vlr_id,
  now()
FROM _emea_roster_20261126 AS roster
JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
ON CONFLICT (season_year, player_id) DO UPDATE
SET team_id = EXCLUDED.team_id,
    roster_status = EXCLUDED.roster_status,
    market_eligible = EXCLUDED.market_eligible,
    source_url = EXCLUDED.source_url,
    confirmed_at = EXCLUDED.confirmed_at;

DO $validate_updated_emea_rosters$
DECLARE
  invalid_team_count integer;
  invalid_assignments integer;
  incorrect_aliases integer;
BEGIN
  WITH expected(team_id, expected_players) AS (
    VALUES
      ('ef2e67a0-bec3-41f9-b981-f18272603226'::uuid, 5),
      ('9473e57a-92d0-4888-9df7-a1f87f727c4e'::uuid, 5),
      ('85194529-a796-47cf-a133-75f469de67dc'::uuid, 5),
      ('2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7'::uuid, 4)
  ), actual AS (
    SELECT season_player.team_id, count(*)::integer AS active_players
    FROM public.vct_season_players AS season_player
    WHERE season_player.season_year = 2027
      AND season_player.roster_status = 'active'
      AND season_player.market_eligible = true
      AND season_player.team_id IN (SELECT team_id FROM expected)
    GROUP BY season_player.team_id
  )
  SELECT count(*)
  INTO invalid_team_count
  FROM expected
  LEFT JOIN actual USING (team_id)
  WHERE COALESCE(actual.active_players, 0) <> expected.expected_players;

  SELECT count(*)
  INTO invalid_assignments
  FROM _emea_roster_20261126 AS roster
  JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  LEFT JOIN public.vct_season_players AS season_player
    ON season_player.season_year = 2027
   AND season_player.player_id = player.id
  WHERE player.team_id IS DISTINCT FROM roster.team_id
     OR season_player.team_id IS DISTINCT FROM roster.team_id
     OR season_player.roster_status IS DISTINCT FROM 'active'
     OR season_player.market_eligible IS DISTINCT FROM true;

  SELECT count(*)
  INTO incorrect_aliases
  FROM _emea_roster_20261126 AS roster
  JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  WHERE player.nickname IS DISTINCT FROM roster.expected_nickname;

  IF invalid_team_count <> 0 THEN
    RAISE EXCEPTION 'Updated EMEA rosters do not match the expected 5/5/5/4 distribution';
  END IF;

  IF invalid_assignments <> 0 THEN
    RAISE EXCEPTION '% players have an invalid team or season assignment', invalid_assignments;
  END IF;

  IF incorrect_aliases <> 0 THEN
    RAISE EXCEPTION '% player aliases do not match the confirmed roster', incorrect_aliases;
  END IF;
END;
$validate_updated_emea_rosters$;

COMMIT;

SELECT
  team.name,
  count(*)::integer AS confirmed_players,
  string_agg(player.nickname, ', ' ORDER BY lower(player.nickname)) AS roster
FROM public.vct_season_players AS season_player
JOIN public.pro_players AS player ON player.id = season_player.player_id
JOIN public.pro_teams AS team ON team.id = season_player.team_id
WHERE season_player.season_year = 2027
  AND season_player.roster_status = 'active'
  AND season_player.market_eligible = true
  AND season_player.team_id IN (
    'ef2e67a0-bec3-41f9-b981-f18272603226'::uuid,
    '9473e57a-92d0-4888-9df7-a1f87f727c4e'::uuid,
    '85194529-a796-47cf-a133-75f469de67dc'::uuid,
    '2c3c2a79-14a4-49b7-8658-fb3f8dfe84c7'::uuid,
    '1bfb564a-3c49-4caf-8e26-d68df234f7e5'::uuid
  )
GROUP BY team.name
ORDER BY team.name;
