-- Alinea la primera jornada con QT DIG∞ vs Gen.G, 11/01/2027 10:00 UTC.
-- Conserva los partidos y rechaza el cambio si hay historial en las jornadas
-- que se consolidan o si alguna fecha/estado ha cambiado desde la revisión.
BEGIN;

LOCK TABLE public.gameweeks, public.matches IN SHARE ROW EXCLUSIVE MODE;

-- Bloquea también las tablas que referencian jornadas para que no se creen
-- registros entre la comprobación de seguridad y la consolidación.
DO $lock_references$
DECLARE v_ref record;
BEGIN
  FOR v_ref IN
    SELECT DISTINCT n.nspname, rel.relname
    FROM pg_constraint c
    JOIN pg_class rel ON rel.oid=c.conrelid
    JOIN pg_namespace n ON n.oid=rel.relnamespace
    WHERE c.contype='f' AND c.confrelid='public.gameweeks'::regclass
    ORDER BY n.nspname,rel.relname
  LOOP
    EXECUTE format('LOCK TABLE %I.%I IN SHARE ROW EXCLUSIVE MODE',v_ref.nspname,v_ref.relname);
  END LOOP;
END;
$lock_references$;

DO $preflight$
BEGIN
  IF now() >= '2027-01-11 10:00:00+00'::timestamptz THEN
    RAISE EXCEPTION 'El primer partido ya ha comenzado; revisión manual necesaria';
  END IF;
  IF (SELECT count(*) FROM public.gameweeks WHERE id IN (8,9,10)
      AND NOT COALESCE(is_locked,false) AND NOT COALESCE(is_final,false)) <> 3 THEN
    RAISE EXCEPTION 'Las jornadas 1 a 3 han cambiado o están bloqueadas';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.gameweeks WHERE id=8 AND name='Jornada 1'
    AND start_date='2026-12-28 23:00:00+00'::timestamptz
    AND end_date='2027-01-04 22:59:59.999+00'::timestamptz)
    OR NOT EXISTS (SELECT 1 FROM public.gameweeks WHERE id=9 AND name='Jornada 2'
    AND start_date='2027-01-04 23:00:00+00'::timestamptz
    AND end_date='2027-01-11 22:59:59.999+00'::timestamptz)
    OR NOT EXISTS (SELECT 1 FROM public.gameweeks WHERE id=10 AND name='Jornada 3'
    AND start_date='2027-01-11 23:00:00+00'::timestamptz
    AND end_date='2027-01-18 22:59:59.999+00'::timestamptz)
  THEN RAISE EXCEPTION 'Las fechas originales ya no coinciden; revisión manual necesaria'; END IF;
  IF EXISTS (SELECT 1 FROM public.matches WHERE gameweek_id IN (8,9,10)
             AND (match_date < '2027-01-11 10:00:00+00'::timestamptz
               OR match_date > '2027-01-18 22:59:59.999+00'::timestamptz)) THEN
    RAISE EXCEPTION 'Existe un partido fuera del nuevo intervalo de la primera jornada';
  END IF;
  IF EXISTS (SELECT 1 FROM public.gameweeks WHERE id>=11
             AND (COALESCE(is_locked,false) OR COALESCE(is_final,false)
                  OR name IS DISTINCT FROM 'Jornada ' || (id-7)::text)) THEN
    RAISE EXCEPTION 'Hay jornadas posteriores modificadas; revisión manual necesaria';
  END IF;
END;
$preflight$;

UPDATE public.matches SET gameweek_id=8 WHERE gameweek_id IN (9,10);

-- Asegura que ningún dato de cualquier tabla con FK a gameweeks se pierde,
-- incluso si esa FK está configurada con ON DELETE CASCADE.
DO $protect_references$
DECLARE v_fk record; v_exists boolean;
BEGIN
  FOR v_fk IN
    SELECT n.nspname, rel.relname, a.attname, array_length(c.conkey,1) AS column_count
    FROM pg_constraint c
    JOIN pg_class rel ON rel.oid=c.conrelid
    JOIN pg_namespace n ON n.oid=rel.relnamespace
    JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=c.conkey[1]
    WHERE c.contype='f' AND c.confrelid='public.gameweeks'::regclass
  LOOP
    IF v_fk.column_count <> 1 THEN
      RAISE EXCEPTION 'Referencia compuesta a gameweeks: revisión manual necesaria';
    END IF;
    IF v_fk.nspname='public' AND v_fk.relname='matches' THEN
      EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I.%I WHERE %I IN (9,10))',
                     v_fk.nspname,v_fk.relname,v_fk.attname) INTO v_exists;
    ELSE
      EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I.%I WHERE %I IN (8,9,10))',
                     v_fk.nspname,v_fk.relname,v_fk.attname) INTO v_exists;
    END IF;
    IF v_exists THEN
      RAISE EXCEPTION 'Hay datos asociados a las jornadas anteriores en %.%; no se ha cambiado nada',
        v_fk.nspname,v_fk.relname;
    END IF;
  END LOOP;
END;
$protect_references$;

DELETE FROM public.gameweeks WHERE id IN (9,10);

UPDATE public.gameweeks
SET start_date='2027-01-11 10:00:00+00'::timestamptz,
    end_date='2027-01-18 22:59:59.999+00'::timestamptz,
    is_active=false, is_locked=false
WHERE id=8;

UPDATE public.gameweeks SET name='Jornada ' || (id-9)::text WHERE id>=11;

COMMIT;

SELECT id,name,start_date,end_date,is_active,is_locked,is_final
FROM public.gameweeks ORDER BY start_date LIMIT 3;
