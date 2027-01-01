-- Only daily reward reminders expire. Claims and all other notifications remain intact.
-- The application hides reminders exactly 24 hours after creation; this hourly job
-- removes them from storage after expiration and after their Madrid reward day ends.
-- Keeping same-day dedupe keys avoids duplicate reminders on the 25-hour DST day.
create or replace function public.cleanup_expired_daily_reward_reminders()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted integer;
begin
  delete from public.notifications
  where type = 'daily_reward_reminder'
    and created_at <= now() - interval '24 hours'
    and (created_at at time zone 'Europe/Madrid')::date
        < (now() at time zone 'Europe/Madrid')::date;
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

revoke all on function public.cleanup_expired_daily_reward_reminders() from public, anon, authenticated;
grant execute on function public.cleanup_expired_daily_reward_reminders() to service_role;

do $$
declare
  existing_job record;
begin
  for existing_job in select jobid from cron.job where jobname = 'spikepick-expire-daily-reward-reminders'
  loop
    perform cron.unschedule(existing_job.jobid);
  end loop;
  perform cron.schedule(
    'spikepick-expire-daily-reward-reminders',
    '17 * * * *',
    'select public.cleanup_expired_daily_reward_reminders();'
  );
end;
$$;

select public.cleanup_expired_daily_reward_reminders() as expired_reminders_removed;
