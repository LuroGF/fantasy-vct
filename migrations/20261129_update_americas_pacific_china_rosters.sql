-- VCT 2027: actualización parcial de Americas, Pacific y China (29/11/2026).
--
-- La fuente de esta migración es la relación de plantillas facilitada por el
-- proyecto. Se excluyen expresamente Cloud9, Nongshim RedForce y QT DIG∞.
-- Dragon Ranger Gaming y Nova Esports tampoco se incluyen porque no aparecen
-- como partners con plantilla en la relación recibida.
--
-- Las plazas sin jugador permanecen vacías: no se arrastran integrantes de la
-- plantilla anterior solo para completar cinco puestos.

BEGIN;

-- Completa identificadores VLR de jugadores que ya estaban en el catálogo.
CREATE TEMP TABLE _vct_2027_vlr_identity_patch (
  expected_nickname text PRIMARY KEY,
  vlr_id text NOT NULL UNIQUE
) ON COMMIT DROP;

INSERT INTO _vct_2027_vlr_identity_patch (expected_nickname, vlr_id)
VALUES
  ('Akame', '13002'),
  ('ara', '11332'),
  ('artzin', '5957'),
  ('basic', '37354'),
  ('crashies', '4'),
  ('Dambi', '31827'),
  ('dgzin', '8873'),
  ('HYUNMIN', '28400'),
  ('Kr1stal', '5796'),
  ('MaKo', '4462'),
  ('Meiy', '6672'),
  ('Nicc', '11524'),
  ('OXY', '18796'),
  ('PatMen', '13744'),
  ('Rossy', '1129'),
  ('Spring', '14125'),
  ('yatsuka', '29843'),
  ('yosemite', '6022'),
  ('Zeus', '46135');

DO $validate_vlr_identity_patch$
DECLARE
  missing_targets integer;
  conflicting_ids integer;
BEGIN
  SELECT count(*)
  INTO missing_targets
  FROM _vct_2027_vlr_identity_patch AS patch
  LEFT JOIN public.pro_players AS player
    ON lower(player.nickname) = lower(patch.expected_nickname)
  WHERE player.id IS NULL;

  SELECT count(*)
  INTO conflicting_ids
  FROM _vct_2027_vlr_identity_patch AS patch
  JOIN public.pro_players AS target
    ON lower(target.nickname) = lower(patch.expected_nickname)
  JOIN public.pro_players AS existing
    ON existing.vlr_id = patch.vlr_id
   AND existing.id <> target.id;

  IF missing_targets <> 0 THEN
    RAISE EXCEPTION '% existing roster players could not be found by nickname', missing_targets;
  END IF;

  IF conflicting_ids <> 0 THEN
    RAISE EXCEPTION '% VLR identifiers already belong to another player', conflicting_ids;
  END IF;
END;
$validate_vlr_identity_patch$;

UPDATE public.pro_players AS player
SET vlr_id = patch.vlr_id
FROM _vct_2027_vlr_identity_patch AS patch
WHERE lower(player.nickname) = lower(patch.expected_nickname)
  AND player.vlr_id IS DISTINCT FROM patch.vlr_id;

-- Nueve integrantes todavía no existían en el catálogo local.
WITH new_players(id, nickname, full_name, role, market_value, vlr_id) AS (
  VALUES
    ('c041817e-0c92-42ba-8e81-c6060edeb7b2'::uuid, 'eeiu',       'Daniel Vucenovic',       'Iniciador',  10000000::bigint, '796'),
    ('c6e7c5a9-58f0-4e98-9b40-0cdfd237a991'::uuid, 'canezerra',  'Alex Banyasz',            'Duelista',   10000000::bigint, '36560'),
    ('183abc0e-ed64-4b28-b092-316154d6b04e'::uuid, 'Aace',       'Souta Itou',              'Flex',       10000000::bigint, '43064'),
    ('8462b155-4510-4093-bb63-03af66ae5da8'::uuid, 'CLZ',        'Hikaru Mizutani',         'Flex',       10000000::bigint, '2615'),
    ('46982703-e713-4316-b334-b58aa1334e77'::uuid, 'Ray',        'Oh Eun-hyuk',             'Controlador',10000000::bigint, '60576'),
    ('02264231-1c8a-4136-bd59-51ec15f4433f'::uuid, 'TenZ',       'Tyson Ngo',                'Flex',       10000000::bigint, '9'),
    ('7c8ad83c-b852-49b7-9b33-52d8cfe7ed49'::uuid, 'KEN',        'Kim Yun-seung',            'Flex',       10000000::bigint, '45962'),
    ('1dcf8218-8d45-4694-baa6-2395b7a9a03e'::uuid, 'alvinboy',   'Alvin Hong',               'Centinela',  10000000::bigint, '17770'),
    ('db59c0ef-7088-428e-b905-200522c3de21'::uuid, 'stew',       'Park Young-chan',          'Flex',       10000000::bigint, '16924')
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

CREATE TEMP TABLE _vct_2027_regional_roster (
  vlr_id text PRIMARY KEY,
  expected_nickname text NOT NULL,
  team_id uuid NOT NULL,
  forced_role text
) ON COMMIT DROP;

INSERT INTO _vct_2027_regional_roster (
  vlr_id,
  expected_nickname,
  team_id,
  forced_role
)
VALUES
  -- AMERICAS ---------------------------------------------------------------
  -- G2 Esports (5)
  ('7873',  'leaf',      'd37fc5b1-af29-41c2-bb88-24abe4d8c96c', NULL),
  ('15500', 'trent',     'd37fc5b1-af29-41c2-bb88-24abe4d8c96c', NULL),
  ('28400', 'HYUNMIN',   'd37fc5b1-af29-41c2-bb88-24abe4d8c96c', 'Duelista'),
  ('8549',  'kiNgg',     'd37fc5b1-af29-41c2-bb88-24abe4d8c96c', NULL),
  ('21659', 'Sato',      'd37fc5b1-af29-41c2-bb88-24abe4d8c96c', NULL),

  -- Leviatán (5). spikeziN conserva el registro histórico de spike.
  ('21251', 'blowz',     '54bf6e2b-a0a8-47b8-b93b-90a14eaef660', NULL),
  ('29243', 'Neon',      '54bf6e2b-a0a8-47b8-b93b-90a14eaef660', NULL),
  ('29242', 'erde',      '54bf6e2b-a0a8-47b8-b93b-90a14eaef660', NULL),
  ('28716', 'lukxo',     '54bf6e2b-a0a8-47b8-b93b-90a14eaef660', NULL),
  ('21661', 'spikeziN',  '54bf6e2b-a0a8-47b8-b93b-90a14eaef660', NULL),

  -- LOUD (5)
  ('10885', 'DaviH',     'c8e9e66f-4fdd-4938-9ec7-ffd5de350128', NULL),
  ('41224', 'tkzin',     'c8e9e66f-4fdd-4938-9ec7-ffd5de350128', NULL),
  ('5957',  'artzin',    'c8e9e66f-4fdd-4938-9ec7-ffd5de350128', 'Controlador'),
  ('37354', 'basic',     'c8e9e66f-4fdd-4938-9ec7-ffd5de350128', 'Flex'),
  ('5395',  'cortezia',  'c8e9e66f-4fdd-4938-9ec7-ffd5de350128', 'Centinela'),

  -- NRG (5)
  ('11225', 'Ethan',     'cfd52166-eb08-4641-bfc4-3d9ace6b6756', NULL),
  ('5132',  'mada',      'cfd52166-eb08-4641-bfc4-3d9ace6b6756', NULL),
  ('11118', 'skuba',     'cfd52166-eb08-4641-bfc4-3d9ace6b6756', NULL),
  ('796',   'eeiu',      'cfd52166-eb08-4641-bfc4-3d9ace6b6756', 'Iniciador'),
  ('4004',  'zekken',    'cfd52166-eb08-4641-bfc4-3d9ace6b6756', 'Duelista'),

  -- Sentinels (5)
  ('1265',  'johnqt',    '01bcad97-b544-433f-98f1-efc0e4718f12', NULL),
  ('2172',  'brawk',     '01bcad97-b544-433f-98f1-efc0e4718f12', NULL),
  ('36560', 'canezerra', '01bcad97-b544-433f-98f1-efc0e4718f12', 'Duelista'),
  ('11494', 'keiko',     '01bcad97-b544-433f-98f1-efc0e4718f12', NULL),
  ('18796', 'OXY',       '01bcad97-b544-433f-98f1-efc0e4718f12', 'Duelista'),

  -- 100 Thieves (2; tres plazas pendientes)
  ('601',   'Asuna',     '1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed', NULL),
  ('4147',  'Cryocells', '1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed', NULL),

  -- KRÜ (1; cuatro plazas pendientes)
  ('10557', 'Darker',    '70d535b4-7cfd-4526-8974-d108ca8566e7', NULL),

  -- MIBR (1; cuatro plazas pendientes)
  ('8873',  'dgzin',     '2bcbfae3-03cc-4ee4-89a0-d1e579517525', 'Duelista'),

  -- PACIFIC ----------------------------------------------------------------
  -- Crazy Raccoon (5)
  ('43064', 'Aace',      '17e67e82-474d-45f2-af58-2437edd92b44', 'Flex'),
  ('13002', 'Akame',     '17e67e82-474d-45f2-af58-2437edd92b44', 'Iniciador'),
  ('2615',  'CLZ',       '17e67e82-474d-45f2-af58-2437edd92b44', 'Flex'),
  ('6672',  'Meiy',      '17e67e82-474d-45f2-af58-2437edd92b44', 'Duelista'),
  ('6668',  'SugarZ3ro', '17e67e82-474d-45f2-af58-2437edd92b44', 'Controlador'),

  -- FULL SENSE (5)
  ('11332', 'ara',       '5d59025b-d24f-4cbd-94e6-83a3aced73ae', 'Duelista'),
  ('13788', 'JitBoyS',   '5d59025b-d24f-4cbd-94e6-83a3aced73ae', NULL),
  ('13784', 'Killua',    '5d59025b-d24f-4cbd-94e6-83a3aced73ae', NULL),
  ('5796',  'Kr1stal',   '5d59025b-d24f-4cbd-94e6-83a3aced73ae', NULL),
  ('27244', 'seph1roth', '5d59025b-d24f-4cbd-94e6-83a3aced73ae', NULL),

  -- Gen.G (5)
  ('31827', 'Dambi',     '209258af-f62c-4059-998b-bee46b66b17a', 'Duelista'),
  ('34974', 'Karon',     '209258af-f62c-4059-998b-bee46b66b17a', NULL),
  ('4462',  'MaKo',      '209258af-f62c-4059-998b-bee46b66b17a', 'Controlador'),
  ('60576', 'Ray',       '209258af-f62c-4059-998b-bee46b66b17a', 'Controlador'),
  ('9196',  't3xture',   '209258af-f62c-4059-998b-bee46b66b17a', NULL),

  -- Paper Rex (5)
  ('9801',  'f0rsakeN',  'af4496f8-ac9c-4b13-bf4b-9b4ec823619f', NULL),
  ('8504',  'invy',      'af4496f8-ac9c-4b13-bf4b-9b4ec823619f', NULL),
  ('13744', 'PatMen',    'af4496f8-ac9c-4b13-bf4b-9b4ec823619f', 'Iniciador'),
  ('25255', 'primmie',   'af4496f8-ac9c-4b13-bf4b-9b4ec823619f', NULL),
  ('17086', 'something', 'af4496f8-ac9c-4b13-bf4b-9b4ec823619f', NULL),

  -- T1 (5)
  ('804',   'BuZz',      '7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0', NULL),
  ('4',     'crashies',  '7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0', 'Iniciador'),
  ('29833', 'iZu',       '7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0', NULL),
  ('485',   'stax',      '7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0', NULL),
  ('9',     'TenZ',      '7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0', 'Flex'),

  -- ZETA DIVISION (5)
  ('34776', 'Absol',     '7d65838f-7591-4f0c-a711-eb23d7a0e8db', NULL),
  ('1960',  'eKo',       '7d65838f-7591-4f0c-a711-eb23d7a0e8db', NULL),
  ('45962', 'KEN',       '7d65838f-7591-4f0c-a711-eb23d7a0e8db', 'Flex'),
  ('12990', 'SyouTa',    '7d65838f-7591-4f0c-a711-eb23d7a0e8db', NULL),
  ('29843', 'yatsuka',   '7d65838f-7591-4f0c-a711-eb23d7a0e8db', 'Duelista'),

  -- GAM Esports (1; cuatro plazas pendientes)
  ('1430',  'crazyguy',  '1743ff9a-2082-4dc3-8379-6809d592f083', NULL),

  -- Rex Regum Qeon (3; dos plazas pendientes)
  ('24895', 'Jemkin',    'fa251efe-7532-4564-a183-176e3a46d463', NULL),
  ('8497',  'Monyet',    'fa251efe-7532-4564-a183-176e3a46d463', NULL),
  ('4871',  'xffero',    'fa251efe-7532-4564-a183-176e3a46d463', NULL),

  -- CHINA ------------------------------------------------------------------
  -- Bilibili Gaming (5)
  ('17770', 'alvinboy',  'd33e7f44-75e7-4cbb-9530-031fa2d850bd', 'Centinela'),
  ('4774',  'Knight',    'd33e7f44-75e7-4cbb-9530-031fa2d850bd', NULL),
  ('10698', 'nephh',     'd33e7f44-75e7-4cbb-9530-031fa2d850bd', NULL),
  ('4742',  'Smoggy',    'd33e7f44-75e7-4cbb-9530-031fa2d850bd', NULL),
  ('4885',  'whzy',      'd33e7f44-75e7-4cbb-9530-031fa2d850bd', NULL),

  -- EDward Gaming (5)
  ('58959', 'iamgrq',    'da32b6cb-5dd4-477d-a815-2c71a24c96c9', NULL),
  ('51244', 'Jieni7',    'da32b6cb-5dd4-477d-a815-2c71a24c96c9', NULL),
  ('1129',  'Rossy',     'da32b6cb-5dd4-477d-a815-2c71a24c96c9', 'Controlador'),
  ('16924', 'stew',      'da32b6cb-5dd4-477d-a815-2c71a24c96c9', 'Flex'),
  ('6022',  'yosemite',  'da32b6cb-5dd4-477d-a815-2c71a24c96c9', 'Centinela'),

  -- Xi Lai Gaming (5)
  ('9803',  'd4v41',     'b89ff9af-f477-4092-8012-bdb13a20d8e7', NULL),
  ('37927', 'happywei',  'b89ff9af-f477-4092-8012-bdb13a20d8e7', NULL),
  ('24308', 'WsLeo',     'b89ff9af-f477-4092-8012-bdb13a20d8e7', NULL),
  ('46135', 'Zeus',      'b89ff9af-f477-4092-8012-bdb13a20d8e7', 'Duelista'),
  ('3520',  'ZmjjKK',    'b89ff9af-f477-4092-8012-bdb13a20d8e7', 'Duelista'),

  -- All Gamers (2; tres plazas pendientes)
  ('7378',  'Jinggg',    '484663c6-c1b9-483c-bb38-a0450276938a', NULL),
  ('14125', 'Spring',    '484663c6-c1b9-483c-bb38-a0450276938a', 'Controlador'),

  -- Trace Esports (3; dos plazas pendientes)
  ('15559', 'CHICHOO',   '84c3e569-5a21-4bd8-8b35-4dddde8cf0cd', NULL),
  ('11524', 'Nicc',      '84c3e569-5a21-4bd8-8b35-4dddde8cf0cd', 'Iniciador'),
  ('3017',  'nobody',    '84c3e569-5a21-4bd8-8b35-4dddde8cf0cd', NULL),

  -- TYLOO (3; dos plazas pendientes)
  ('7849',  'SiuFatBB',  'cb1087de-6ae6-401c-9550-1f5ee9466592', NULL),
  ('41739', 'slowly',    'cb1087de-6ae6-401c-9550-1f5ee9466592', NULL),
  ('36685', 'Splash',    'cb1087de-6ae6-401c-9550-1f5ee9466592', NULL),

  -- Weibo Gaming (1; cuatro plazas pendientes)
  ('2170',  'BABYBAY',   'fa0fd2f8-2af6-45b4-b09b-3d00138be00d', NULL),

  -- JD Gaming (2; tres plazas pendientes)
  ('7857',  'BerLIN',    'f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3', NULL),
  ('64969', 'crownfisher','f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3', NULL);

DO $validate_regional_roster_sources$
DECLARE
  unresolved_players integer;
  duplicated_vlr_ids integer;
BEGIN
  SELECT count(*)
  INTO unresolved_players
  FROM _vct_2027_regional_roster AS roster
  LEFT JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  WHERE player.id IS NULL;

  SELECT count(*)
  INTO duplicated_vlr_ids
  FROM (
    SELECT player.vlr_id
    FROM public.pro_players AS player
    JOIN _vct_2027_regional_roster AS roster ON roster.vlr_id = player.vlr_id
    GROUP BY player.vlr_id
    HAVING count(*) <> 1
  ) AS duplicates;

  IF unresolved_players <> 0 THEN
    RAISE EXCEPTION '% roster players could not be resolved by VLR ID', unresolved_players;
  END IF;

  IF duplicated_vlr_ids <> 0 THEN
    RAISE EXCEPTION '% roster VLR IDs resolve to multiple local players', duplicated_vlr_ids;
  END IF;
END;
$validate_regional_roster_sources$;

-- Limpia únicamente los 24 equipos incluidos. Los tres equipos omitidos y los
-- clubes sin condición de partner quedan completamente fuera del alcance.
UPDATE public.pro_players AS player
SET team_id = NULL
WHERE player.team_id IN (
    SELECT DISTINCT roster.team_id
    FROM _vct_2027_regional_roster AS roster
  )
  AND NOT EXISTS (
    SELECT 1
    FROM _vct_2027_regional_roster AS roster
    WHERE roster.vlr_id = player.vlr_id
  );

UPDATE public.pro_players AS player
SET team_id = roster.team_id,
    nickname = roster.expected_nickname,
    role = COALESCE(roster.forced_role, player.role)
FROM _vct_2027_regional_roster AS roster
WHERE player.vlr_id = roster.vlr_id;

UPDATE public.vct_season_players AS season_player
SET roster_status = 'inactive',
    market_eligible = false,
    confirmed_at = NULL
WHERE season_player.season_year = 2027
  AND (
    season_player.team_id IN (
      SELECT DISTINCT roster.team_id
      FROM _vct_2027_regional_roster AS roster
    )
    OR season_player.player_id IN (
      SELECT player.id
      FROM public.pro_players AS player
      JOIN _vct_2027_regional_roster AS roster ON roster.vlr_id = player.vlr_id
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
FROM _vct_2027_regional_roster AS roster
JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
ON CONFLICT (season_year, player_id) DO UPDATE
SET team_id = EXCLUDED.team_id,
    roster_status = EXCLUDED.roster_status,
    market_eligible = EXCLUDED.market_eligible,
    source_url = EXCLUDED.source_url,
    confirmed_at = EXCLUDED.confirmed_at;

DO $validate_updated_regional_rosters$
DECLARE
  invalid_team_counts integer;
  invalid_assignments integer;
  invalid_aliases integer;
BEGIN
  WITH expected(team_id, expected_players) AS (
    VALUES
      -- Americas: 5/5/5/5/5/2/1/1
      ('d37fc5b1-af29-41c2-bb88-24abe4d8c96c'::uuid, 5),
      ('54bf6e2b-a0a8-47b8-b93b-90a14eaef660'::uuid, 5),
      ('c8e9e66f-4fdd-4938-9ec7-ffd5de350128'::uuid, 5),
      ('cfd52166-eb08-4641-bfc4-3d9ace6b6756'::uuid, 5),
      ('01bcad97-b544-433f-98f1-efc0e4718f12'::uuid, 5),
      ('1e6b49b9-be4d-4f2b-a146-1ed7a9a6fbed'::uuid, 2),
      ('70d535b4-7cfd-4526-8974-d108ca8566e7'::uuid, 1),
      ('2bcbfae3-03cc-4ee4-89a0-d1e579517525'::uuid, 1),
      -- Pacific: 5/5/5/5/5/5/1/3
      ('17e67e82-474d-45f2-af58-2437edd92b44'::uuid, 5),
      ('5d59025b-d24f-4cbd-94e6-83a3aced73ae'::uuid, 5),
      ('209258af-f62c-4059-998b-bee46b66b17a'::uuid, 5),
      ('af4496f8-ac9c-4b13-bf4b-9b4ec823619f'::uuid, 5),
      ('7530fa5c-a2bb-404c-bcb4-e0e0dc2f9fb0'::uuid, 5),
      ('7d65838f-7591-4f0c-a711-eb23d7a0e8db'::uuid, 5),
      ('1743ff9a-2082-4dc3-8379-6809d592f083'::uuid, 1),
      ('fa251efe-7532-4564-a183-176e3a46d463'::uuid, 3),
      -- China: 5/5/5/2/3/3/1/2
      ('d33e7f44-75e7-4cbb-9530-031fa2d850bd'::uuid, 5),
      ('da32b6cb-5dd4-477d-a815-2c71a24c96c9'::uuid, 5),
      ('b89ff9af-f477-4092-8012-bdb13a20d8e7'::uuid, 5),
      ('484663c6-c1b9-483c-bb38-a0450276938a'::uuid, 2),
      ('84c3e569-5a21-4bd8-8b35-4dddde8cf0cd'::uuid, 3),
      ('cb1087de-6ae6-401c-9550-1f5ee9466592'::uuid, 3),
      ('fa0fd2f8-2af6-45b4-b09b-3d00138be00d'::uuid, 1),
      ('f21f7d4b-70dd-49fd-8d41-bcd48d96b8b3'::uuid, 2)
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
  INTO invalid_team_counts
  FROM expected
  LEFT JOIN actual USING (team_id)
  WHERE COALESCE(actual.active_players, 0) <> expected.expected_players;

  SELECT count(*)
  INTO invalid_assignments
  FROM _vct_2027_regional_roster AS roster
  JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  LEFT JOIN public.vct_season_players AS season_player
    ON season_player.season_year = 2027
   AND season_player.player_id = player.id
  WHERE player.team_id IS DISTINCT FROM roster.team_id
     OR season_player.team_id IS DISTINCT FROM roster.team_id
     OR season_player.roster_status IS DISTINCT FROM 'active'
     OR season_player.market_eligible IS DISTINCT FROM true;

  SELECT count(*)
  INTO invalid_aliases
  FROM _vct_2027_regional_roster AS roster
  JOIN public.pro_players AS player ON player.vlr_id = roster.vlr_id
  WHERE player.nickname IS DISTINCT FROM roster.expected_nickname;

  IF invalid_team_counts <> 0 THEN
    RAISE EXCEPTION '% teams do not have the expected partial roster size', invalid_team_counts;
  END IF;

  IF invalid_assignments <> 0 THEN
    RAISE EXCEPTION '% players have an invalid team or season assignment', invalid_assignments;
  END IF;

  IF invalid_aliases <> 0 THEN
    RAISE EXCEPTION '% aliases do not match the supplied roster', invalid_aliases;
  END IF;
END;
$validate_updated_regional_rosters$;

COMMIT;

SELECT
  team.region,
  team.name,
  count(*)::integer AS confirmed_players,
  string_agg(player.nickname, ', ' ORDER BY lower(player.nickname)) AS roster
FROM public.vct_season_players AS season_player
JOIN public.pro_players AS player ON player.id = season_player.player_id
JOIN public.pro_teams AS team ON team.id = season_player.team_id
WHERE season_player.season_year = 2027
  AND season_player.roster_status = 'active'
  AND season_player.market_eligible = true
  AND team.vlr_id IN (
    '11058', '2359', '6961', '1034', '2', '120', '2355', '7386',
    '277', '4050', '17', '624', '14', '5448', '23700', '878',
    '12010', '1120', '13581', '1119', '12685', '731', '1224', '13576'
  )
GROUP BY team.region, team.name
ORDER BY team.region, team.name;
