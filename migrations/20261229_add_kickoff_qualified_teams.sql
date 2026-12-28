-- Equipos clasificados para VCT Kickoff 2027, inventario VLR revisado.
-- Los IDs, fotos, valores, roles e historiales existentes se conservan.
-- Roles de jugadores nuevos: Flex provisional.
BEGIN;

LOCK TABLE public.pro_teams, public.pro_players, public.vct_season_teams,
           public.vct_season_players IN SHARE ROW EXCLUSIVE MODE;

CREATE TEMP TABLE kickoff_teams (vlr_id text PRIMARY KEY, name text NOT NULL, tag text NOT NULL, region text NOT NULL, team_id uuid) ON COMMIT DROP;
INSERT INTO kickoff_teams(vlr_id,name,tag,region) VALUES
  ('14461','Barça eSports','BAR','EMEA'),
  ('7967','Mandatory','MDR','EMEA'),
  ('4572','Galatasaray','GS','EMEA'),
  ('23069','Mix My Miks','MMM','EMEA'),
  ('9353','Shopify Rebellion Black','SRB','AMERICAS'),
  ('15072','2Game Esports','2G','AMERICAS'),
  ('367','9z Globant','9ZG','AMERICAS'),
  ('5038','YFP','YFP','AMERICAS'),
  ('11229','VARREL','VL','PACIFIC'),
  ('18299','QT DIG∞','QTD','PACIFIC'),
  ('17167','Xipto Esports','XIP','PACIFIC'),
  ('623','Sharper Esports','SP','PACIFIC'),
  ('11981','Dragon Ranger Gaming','DRG','CHINA'),
  ('12064','Nova Esports','NOVA','CHINA'),
  ('20603','A Team','AT','CHINA'),
  ('19531','Any Questions Gaming','AQ','CHINA');

CREATE TEMP TABLE kickoff_players (team_vlr_id text NOT NULL,vlr_id text PRIMARY KEY,nickname text NOT NULL,full_name text NOT NULL,roster_status text NOT NULL,expected_existing_id uuid,player_id uuid) ON COMMIT DROP;
INSERT INTO kickoff_players(team_vlr_id,vlr_id,nickname,full_name,roster_status,expected_existing_id) VALUES
  ('14461','292','Fit1nho','Adolfo Gallego','active',NULL),
  ('14461','24424','Pa1ze','Mohammad Khatib','active',NULL),
  ('14461','3127','MONSTEERR','Ondřej Petrů','active',NULL),
  ('14461','45494','Proxh','Yusuf Emre Tunc','active','c0dd15a6-e13f-4a32-a4ad-71e5a89f42ee'::uuid),
  ('14461','1885','purp0','Semyon Borchev','active','783e1ce1-27c1-42ee-a7c2-0739c96f2ad0'::uuid),
  ('7967','565','starxo','Patryk Kopczynski','active','dcd7f758-be50-4290-84fa-9d4283c4d453'::uuid),
  ('7967','21610','runneR','Emil Trajkovski','active',NULL),
  ('7967','18350','MiniBoo','Dominykas Lukaševičius','active',NULL),
  ('7967','12928','Veqaj','Sylvain Pattyn','active',NULL),
  ('7967','13258','CyvOph','Clement Millard','substitute','912224b8-4f7b-40bc-8826-e4819d1b0367'::uuid),
  ('7967','113','HyP','Damien Souville','substitute',NULL),
  ('4572','12670','nekky','Anıl Dağdeviren','active','0d795000-8846-4f51-bb42-8c69dfd890ff'::uuid),
  ('4572','13545','WerlasS','Metin Ünal','active',NULL),
  ('4572','10152','Padisah','Onur Dönmez','active',NULL),
  ('4572','13557','Zeask','Muhammed Yusuf Şahin','active',NULL),
  ('4572','33551','Slaughter','İrfancan Çakıl','active',NULL),
  ('23069','40587','nysHAA','Erwann Gougam','active',NULL),
  ('23069','10137','ip0TT','Yiğit Karadeniz','active',NULL),
  ('23069','15969','Yuta','Damien Perosa','active',NULL),
  ('23069','54973','Neptunee','Neptunee','active',NULL),
  ('23069','54425','Tr0mA','Tr0mA','active',NULL),
  ('9353','24228','Smoke','Dylan Taplin','active',NULL),
  ('9353','8082','zander','Alexander Dituri','active',NULL),
  ('9353','30470','Kyu','Mirel Braco Hrustemovic','active',NULL),
  ('9353','4828','NiSMO','Marc-Andre Tayar','active',NULL),
  ('9353','24553','Boni','Boni','active',NULL),
  ('15072','14950','gobera','Vitor Gobo','active',NULL),
  ('15072','20240','xenom','Eduardo Soeiro','active',NULL),
  ('15072','1566','prozin','Wallacy Sales','active',NULL),
  ('15072','3455','Zanatsu','Carlos Eduardo','active',NULL),
  ('15072','651','frz','Leandro Gomes','active',NULL),
  ('367','3424','Siduzord','Renan Siduoski','active',NULL),
  ('367','41135','Dantedeu5','Jesús Federico Larrosa','active','222e9ed2-f6cd-46b5-8594-dd6a2bd861c8'::uuid),
  ('367','3828','Tacolilla','Vicente Compagnon','active',NULL),
  ('367','1311','Melser','Marco Eliot Machuca Amaro','active',NULL),
  ('367','13860','rubkkoide','Facundo Chavez','active',NULL),
  ('5038','3685','flyuh','Xavier Carlson','active',NULL),
  ('5038','34057','Jerrwin','Gurjiwan Gill','active','deac7e28-d1ee-480a-99d6-aac5f592a22e'::uuid),
  ('5038','7458','moose','Kaleb Jayne','active',NULL),
  ('5038','39021','Notexxd','Jaden Anderson','active',NULL),
  ('5038','20959','toozy','Anthony De Leon','active',NULL),
  ('11229','48925','Raxcal','Kim Min-seok (김민석)','active','973d5cfd-ed51-47fc-a7b5-e188e0e5ea00'::uuid),
  ('11229','42733','XuNa','Kim Tae-geon (김태건)','active',NULL),
  ('11229','25017','Ash','Ha Hyun-cheol (하현철)','active','0b6ce4f4-e074-455c-9199-335041a35d47'::uuid),
  ('11229','11600','Foxy9','Jung Jae-sung (정재성)','active','9e6543be-f3a7-4648-8638-a6cefb6f306b'::uuid),
  ('11229','4052','Jinboong','Kim Jin-won (김진원)','active',NULL),
  ('18299','48431','Kippei','Kippei Suzuki','active',NULL),
  ('18299','10628','Misaya','Misaya','active',NULL),
  ('18299','29840','yuran','Yushin Hato','active',NULL),
  ('18299','13039','Meteor','Kim Tae-oh (김태오)','active','07553308-f626-445e-a7cd-b306fea53e8a'::uuid),
  ('18299','29839','TenTen','Kim Tae-young (김태영)','active',NULL),
  ('17167','41702','canady','Napatr Worajak','active',NULL),
  ('17167','48516','doffy','Worlalop Thangsiri','active',NULL),
  ('17167','2366','aLerT','Wattanachok Yingnakorn','active',NULL),
  ('17167','23062','Surf','Thanachart Rungapajaratkul','active',NULL),
  ('17167','41694','endoist','Natthanon Ammaree','active',NULL),
  ('623','3401','PTC','Kititkawin Rattanasukol','active',NULL),
  ('623','12098','Kadoom','Kantapong Kingthong','active',NULL),
  ('623','15897','Apinya','Apinya Laotaew','active',NULL),
  ('623','8582','Laz','Kittikawin Jirawatkakan','active',NULL),
  ('623','19150','niffy','Patcharapon Junman','active',NULL),
  ('11981','4705','Flex1n','Lo Rui (罗瑞)','active',NULL),
  ('11981','3028','Life','Qu Donghao (瞿东豪)','active','00e2b4d0-9c9f-4401-a464-bd1bc114b9b6'::uuid),
  ('11981','19530','AAAAY','Zhang Yang (张杨)','active','b0d1433d-a98e-4018-8446-459f10ba4fc9'::uuid),
  ('11981','31753','SpiritZ1','Lin Dingyu (林定宇)','active','44ab8cee-9def-4a6d-8ed1-49a336224203'::uuid),
  ('11981','19677','lucas','Yunkun Lu (路昀昆)','active','70352898-da05-4643-901d-9d971f7787f7'::uuid),
  ('11981','55817','Verse','Zhou Zijun (周子钧)','substitute','26afcc43-de69-4b07-8628-195917a212ed'::uuid),
  ('12064','43007','qiutiaN','Bijan Moeinzadeh (慕英毕强)','active','6b970f65-61a4-42ff-819c-29492bfe0d44'::uuid),
  ('12064','39697','cb','Wang Qingchuan (王庆川)','active','72ccd3bb-49ff-4ed6-bdbd-94d1d325f7e7'::uuid),
  ('12064','46460','Ezeir','Zhao Zejun (赵泽骏)','active','218a7fd2-6b76-449f-8a7d-922cc1c63a0c'::uuid),
  ('12064','41054','GuanG','Guang Honglin (光洪霖)','active','eaf72889-5c71-44ac-badf-e2d3fa97d1d3'::uuid),
  ('12064','45492','swagzor','Mikhail Vaniushin','active','63bf8ac0-38ca-4bbf-bb5d-c7280b550604'::uuid),
  ('12064','39060','kodeth','Bo Li','substitute',NULL),
  ('12064','34181','GREEN','Qiu Jianzhi (邱建智)','substitute',NULL),
  ('20603','14431','monk','Wang Haoyu (王浩宇)','active',NULL),
  ('20603','56305','Folykiki','Folykiki','active',NULL),
  ('20603','8240','Layla','Hoàng Đức Hùng','active',NULL),
  ('20603','4880','nizhaoTZH','Tang Zehao (唐哲昊)','active',NULL),
  ('20603','7107','neveR','Vsevolod Suslov','active',NULL),
  ('20603','14444','Eren','Yang Zhengwei (杨曾威)','substitute',NULL),
  ('20603','42513','Dingwei','Wei Dingwei (魏定伟)','substitute',NULL),
  ('20603','15549','Pink','Li Songyuan (李松原)','substitute',NULL),
  ('20603','14440','Chaos','Chen Junlin (陈俊霖)','substitute',NULL),
  ('19531','7426','Juicy','Tyler James Aeria','active',NULL),
  ('19531','39485','Scales','Zhang Zhen (张震)','active','fb817946-c82f-46a9-8599-a0037567b6aa'::uuid),
  ('19531','13768','S1Mon','Hsien Meng-Hsun (谢孟勋)','active',NULL),
  ('19531','47101','5CM','Ding Xuanpeng (丁宣鹏)','active',NULL),
  ('19531','3722','koalanoob','Gianfranco Potestio','active','9d60d4a4-7aa7-46e8-9872-88bc7874cfab'::uuid),
  ('19531','58958','Yanggg','Yang Wenbo (杨文博)','substitute',NULL);

DO $validate$
BEGIN
  IF (SELECT count(*) FROM kickoff_teams)<>16 OR (SELECT count(*) FROM kickoff_players)<>89 THEN
    RAISE EXCEPTION 'Inventario inesperado';
  END IF;
  IF EXISTS (SELECT 1 FROM kickoff_teams k WHERE
    (SELECT count(*) FROM public.pro_teams t WHERE t.vlr_id=k.vlr_id OR lower(t.name)=lower(k.name) OR lower(t.tag)=lower(k.tag))>1
    OR EXISTS (SELECT 1 FROM public.pro_teams t WHERE (lower(t.name)=lower(k.name) OR lower(t.tag)=lower(k.tag)) AND t.vlr_id IS NOT NULL AND t.vlr_id<>k.vlr_id)
  ) THEN RAISE EXCEPTION 'Conflicto de identidad o abreviatura de equipo'; END IF;
  IF EXISTS (SELECT 1 FROM kickoff_players k WHERE
    (SELECT count(*) FROM public.pro_players p WHERE p.vlr_id=k.vlr_id OR lower(p.nickname)=lower(k.nickname))>1
    OR EXISTS (SELECT 1 FROM public.pro_players p WHERE lower(p.nickname)=lower(k.nickname) AND p.vlr_id IS NOT NULL AND p.vlr_id<>k.vlr_id)
    OR (k.expected_existing_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.pro_players p WHERE p.id=k.expected_existing_id AND (p.vlr_id=k.vlr_id OR (p.vlr_id IS NULL AND lower(p.nickname)=lower(k.nickname)))))
    OR (k.expected_existing_id IS NULL AND EXISTS (
      SELECT 1 FROM public.pro_players p
      LEFT JOIN public.pro_teams t ON t.id=p.team_id
      WHERE (p.vlr_id=k.vlr_id OR lower(p.nickname)=lower(k.nickname))
        AND (p.vlr_id IS DISTINCT FROM k.vlr_id
             OR lower(p.nickname) IS DISTINCT FROM lower(k.nickname)
             OR t.vlr_id IS DISTINCT FROM k.team_vlr_id)
    ))
  ) THEN RAISE EXCEPTION 'Conflicto o cambio de identidad de jugador; revisar antes de continuar'; END IF;
  IF EXISTS (SELECT 1 FROM kickoff_players k JOIN public.pro_players p ON p.id=k.expected_existing_id OR (k.expected_existing_id IS NULL AND p.vlr_id=k.vlr_id)
     JOIN public.vct_season_players s ON s.player_id=p.id AND s.season_year=2027 AND s.market_eligible=true
     JOIN public.pro_teams t ON t.id=s.team_id WHERE t.vlr_id IS DISTINCT FROM k.team_vlr_id) THEN
    RAISE EXCEPTION 'Un jugador ya está activo en otro equipo de 2027; revisión manual necesaria';
  END IF;
END;
$validate$;

UPDATE kickoff_teams k SET team_id=t.id FROM public.pro_teams t WHERE t.vlr_id=k.vlr_id OR lower(t.name)=lower(k.name) OR lower(t.tag)=lower(k.tag);
INSERT INTO public.pro_teams (id,name,tag,region,vlr_id,source_key)
SELECT gen_random_uuid(),name,tag,lower(region),vlr_id,'vct-2027-kickoff:'||vlr_id FROM kickoff_teams WHERE team_id IS NULL;
UPDATE kickoff_teams k SET team_id=t.id FROM public.pro_teams t WHERE t.vlr_id=k.vlr_id AND k.team_id IS NULL;
UPDATE public.pro_teams t SET vlr_id=COALESCE(t.vlr_id,k.vlr_id) FROM kickoff_teams k WHERE t.id=k.team_id;

INSERT INTO public.vct_season_teams(season_year,team_id,region,confirmation_status,fantasy_eligible,source_url,confirmed_at)
SELECT 2027,team_id,region,'confirmed',true,'https://www.vlr.gg/team/'||vlr_id,now() FROM kickoff_teams WHERE true
ON CONFLICT(season_year,team_id) DO UPDATE SET region=EXCLUDED.region,confirmation_status=EXCLUDED.confirmation_status,fantasy_eligible=true,source_url=EXCLUDED.source_url,confirmed_at=EXCLUDED.confirmed_at;

-- Un registro separado identifica el acceso por Kickoff: no convierte a estas
-- organizaciones en franquiciadas ni desactiva automáticamente a sus jugadores.
CREATE TABLE IF NOT EXISTS public.vct_competition_qualifications (
  season_year smallint NOT NULL, competition_key text NOT NULL, team_id uuid NOT NULL,
  qualification_type text NOT NULL CHECK(qualification_type IN ('open','visitor')),
  source_url text NOT NULL, created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (season_year,competition_key,team_id),
  FOREIGN KEY (season_year,team_id) REFERENCES public.vct_season_teams(season_year,team_id) ON DELETE RESTRICT
);
ALTER TABLE public.vct_competition_qualifications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.vct_competition_qualifications FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.vct_competition_qualifications TO authenticated;
GRANT ALL ON public.vct_competition_qualifications TO service_role;
DROP POLICY IF EXISTS kickoff_qualifications_read ON public.vct_competition_qualifications;
CREATE POLICY kickoff_qualifications_read ON public.vct_competition_qualifications FOR SELECT TO authenticated USING (true);
INSERT INTO public.vct_competition_qualifications(season_year,competition_key,team_id,qualification_type,source_url)
SELECT 2027,'kickoff-2027',team_id,
       CASE WHEN vlr_id IN ('11981','12064') THEN 'visitor' ELSE 'open' END,
       CASE region
         WHEN 'EMEA' THEN 'https://www.vlr.gg/805237/emea-kickoff-oq-recap-bar-a-mandatory-galatasaray-and-mix-my-miks'
         WHEN 'AMERICAS' THEN 'https://www.vlr.gg/805146/americas-kickoff-oq-recap-srb-2g-9z-and-yfp'
         WHEN 'PACIFIC' THEN 'https://www.vlr.gg/805112/pacific-kickoff-oq-recap-varrel-qt-dig-xipto-sharper'
         WHEN 'CHINA' THEN 'https://www.vlr.gg/805198/china-kickoff-oq-recap-any-questions-gaming-and-a-team'
       END
FROM kickoff_teams WHERE true
ON CONFLICT(season_year,competition_key,team_id) DO UPDATE SET qualification_type=EXCLUDED.qualification_type,source_url=EXCLUDED.source_url;

UPDATE kickoff_players k SET player_id=p.id FROM public.pro_players p
WHERE p.id=k.expected_existing_id OR (k.expected_existing_id IS NULL AND p.vlr_id=k.vlr_id AND lower(p.nickname)=lower(k.nickname));
INSERT INTO public.pro_players(id,nickname,full_name,role,market_value,vlr_id)
SELECT gen_random_uuid(),nickname,full_name,'Flex',10000000::bigint,vlr_id FROM kickoff_players WHERE player_id IS NULL;
UPDATE kickoff_players k SET player_id=p.id FROM public.pro_players p WHERE p.vlr_id=k.vlr_id AND k.player_id IS NULL;
UPDATE public.pro_players p SET team_id=t.team_id,vlr_id=COALESCE(p.vlr_id,k.vlr_id)
FROM kickoff_players k JOIN kickoff_teams t ON t.vlr_id=k.team_vlr_id WHERE p.id=k.player_id;
INSERT INTO public.vct_season_players(season_year,player_id,team_id,roster_status,market_eligible,source_url,confirmed_at)
SELECT 2027,k.player_id,t.team_id,k.roster_status,true,'https://www.vlr.gg/player/'||k.vlr_id,now()
FROM kickoff_players k JOIN kickoff_teams t ON t.vlr_id=k.team_vlr_id WHERE true
ON CONFLICT(season_year,player_id) DO UPDATE SET team_id=EXCLUDED.team_id,roster_status=EXCLUDED.roster_status,market_eligible=true,source_url=EXCLUDED.source_url,confirmed_at=EXCLUDED.confirmed_at;

-- Conserva el vínculo del jugador con este evento aunque cambie de equipo o
-- deje de ser elegible para el mercado en una competición posterior.
CREATE TABLE IF NOT EXISTS public.vct_competition_players (
  season_year smallint NOT NULL,
  competition_key text NOT NULL,
  team_id uuid NOT NULL,
  player_id uuid NOT NULL REFERENCES public.pro_players(id) ON DELETE RESTRICT,
  roster_status_at_registration text NOT NULL CHECK (roster_status_at_registration IN ('active','substitute')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (season_year,competition_key,team_id,player_id),
  FOREIGN KEY (season_year,competition_key,team_id)
    REFERENCES public.vct_competition_qualifications(season_year,competition_key,team_id) ON DELETE RESTRICT
);
ALTER TABLE public.vct_competition_players ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.vct_competition_players FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.vct_competition_players TO authenticated;
GRANT ALL ON public.vct_competition_players TO service_role;
DROP POLICY IF EXISTS kickoff_competition_players_read ON public.vct_competition_players;
CREATE POLICY kickoff_competition_players_read ON public.vct_competition_players FOR SELECT TO authenticated USING (true);
INSERT INTO public.vct_competition_players (season_year,competition_key,team_id,player_id,roster_status_at_registration)
SELECT 2027,'kickoff-2027',t.team_id,k.player_id,k.roster_status
FROM kickoff_players k JOIN kickoff_teams t ON t.vlr_id=k.team_vlr_id WHERE true
ON CONFLICT (season_year,competition_key,team_id,player_id) DO UPDATE
SET roster_status_at_registration=EXCLUDED.roster_status_at_registration;

-- La reparación histórica se usa al crear o unir una liga. No debe borrar de
-- una plantilla a quien participó en un evento y luego dejó de ser fichable.
-- Se conserva el resto de la función instalada; si no coincide con la versión
-- auditada, se aborta la migración en lugar de sustituir lógica desconocida.
DO $protect_owned_rosters$
DECLARE
  v_source text := pg_get_functiondef('public.repair_vct_2027_initial_roster(uuid,uuid)'::regprocedure);
  v_first text := 'AND NOT public.is_vct_2027_market_eligible(roster.player_id)';
  v_second text := 'AND ranked.role_position > 2';
  v_guard text := ' AND NOT EXISTS (SELECT 1 FROM public.vct_competition_players cp WHERE cp.player_id = roster.player_id)';
  v_first_new text;
  v_second_new text;
BEGIN
  v_first_new := v_first || v_guard;
  v_second_new := v_second || v_guard;
  IF position(v_first_new IN v_source)>0 AND position(v_second_new IN v_source)>0 THEN
    RETURN;
  END IF;
  IF (length(v_source)-length(replace(v_source,v_first,'')))/length(v_first)<>1
     OR (length(v_source)-length(replace(v_source,v_second,'')))/length(v_second)<>1
     OR position(v_guard IN v_source)>0 THEN
    RAISE EXCEPTION 'La función de reparación no coincide con la versión auditada; revisión manual necesaria';
  END IF;
  EXECUTE replace(replace(v_source,v_first,v_first_new),v_second,v_second_new);
END;
$protect_owned_rosters$;

DO $check$
BEGIN
  IF (SELECT count(*) FROM kickoff_teams WHERE team_id IS NOT NULL)<>16 OR (SELECT count(*) FROM kickoff_players WHERE player_id IS NOT NULL)<>89
  OR EXISTS(SELECT 1 FROM kickoff_players k JOIN kickoff_teams t ON t.vlr_id=k.team_vlr_id LEFT JOIN public.pro_players p ON p.id=k.player_id LEFT JOIN public.vct_season_players s ON s.season_year=2027 AND s.player_id=k.player_id WHERE p.team_id IS DISTINCT FROM t.team_id OR p.vlr_id IS DISTINCT FROM k.vlr_id OR s.team_id IS DISTINCT FROM t.team_id OR s.roster_status IS DISTINCT FROM k.roster_status OR s.market_eligible IS DISTINCT FROM true)
  THEN RAISE EXCEPTION 'No se ha podido validar la incorporación completa'; END IF;
END;
$check$;

COMMIT;

SELECT t.region,t.name,count(s.player_id) FILTER (WHERE s.market_eligible) AS eligible_players,
       count(s.player_id) FILTER (WHERE s.market_eligible AND s.roster_status='substitute') AS substitutes
FROM public.vct_competition_qualifications q JOIN public.pro_teams t ON t.id=q.team_id
LEFT JOIN public.vct_season_players s ON s.season_year=q.season_year AND s.team_id=q.team_id
WHERE q.season_year=2027 AND q.competition_key='kickoff-2027'
GROUP BY t.region,t.name ORDER BY t.region,t.name;
