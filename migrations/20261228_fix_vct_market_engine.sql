-- Preserve the existing hourly cron job and the daily offer/listing tasks,
-- but generate auctions using the VCT 2027 eligibility rules.
BEGIN;

CREATE OR REPLACE FUNCTION public.run_daily_market_engine()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  v_market_date date := (now() AT TIME ZONE 'Europe/Madrid')::date;
  v_league record;
BEGIN
  PERFORM public.resolve_expired_market_auctions();
  PERFORM public.expire_player_listings();
  PERFORM public.expire_league_offers();
  PERFORM public.generate_daily_league_offers(v_market_date);
  PERFORM public.open_scheduled_markets();

  FOR v_league IN
    SELECT l.id FROM public.leagues AS l
    WHERE EXISTS (
      SELECT 1 FROM public.league_participants AS lp WHERE lp.league_id = l.id
    )
  LOOP
    PERFORM public.ensure_vct_2027_market(v_league.id, 10);
  END LOOP;
END;
$function$;

-- Repair current cycles without settling auctions or touching any bid.
-- ensure_vct_2027_market only removes ineligible auctions without bids.
DO $repair$
DECLARE
  v_league record;
BEGIN
  FOR v_league IN
    SELECT l.id FROM public.leagues AS l
    WHERE EXISTS (
      SELECT 1 FROM public.league_participants AS lp WHERE lp.league_id = l.id
    )
  LOOP
    PERFORM public.ensure_vct_2027_market(v_league.id, 10);
  END LOOP;
END;
$repair$;

COMMIT;

-- Verify the currently open market after applying the repair.
SELECT l.name AS league,
       count(a.id) AS open_auctions,
       count(a.id) FILTER (WHERE public.is_vct_2027_market_eligible(a.player_id)) AS eligible_auctions,
       count(a.id) FILTER (WHERE NOT public.is_vct_2027_market_eligible(a.player_id)) AS ineligible_auctions
FROM public.leagues AS l
LEFT JOIN public.market_auctions AS a
  ON a.league_id = l.id AND a.status = 'open' AND a.ends_at > now()
WHERE EXISTS (SELECT 1 FROM public.league_participants AS lp WHERE lp.league_id = l.id)
GROUP BY l.id, l.name
ORDER BY l.name;
