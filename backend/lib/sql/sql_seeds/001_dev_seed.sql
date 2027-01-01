-- Dummy data for DEV AND TEST ONLY. Run after calendar_schema.sql.
-- Safe to run more than once: existing categories and event titles are skipped.
-- Dates are relative to the day you run it, so there is always past and future data.
BEGIN;

SET LOCAL timezone = 'Europe/Stockholm';

INSERT INTO calendar.category (name, color) VALUES
    ('Work',     '#3B82F6'),
    ('Personal', '#10B981'),
    ('Health',   '#EF4444'),
    ('Travel',   '#F59E0B'),
    ('Birthday', '#8B5CF6'),
    ('Unused',   '#6B7280')   -- no events, for testing empty states
ON CONFLICT ((lower(name))) DO NOTHING;

INSERT INTO calendar.event (category_id, title, date_start, date_end, body)
SELECT c.id,
       s.title,
       date_trunc('day', now()) + s.starts_at,
       date_trunc('day', now()) + s.starts_at + s.duration,
       s.body
FROM (VALUES
    -- category, title, start (from today 00:00), duration, body
    ('Work',     'Sprint retrospective',  interval '-14 days 15 hours', interval '1 hour',     'What went well and what to improve.'),
    ('Health',   'Dentist appointment',   interval '-7 days 8 hours',   interval '45 minutes', NULL),
    ('Personal', 'Dinner with friends',   interval '-2 days 18 hours',  interval '3 hours',    'Bring dessert.'),
    ('Work',     'Daily standup',         interval '9 hours',           interval '15 minutes', NULL),
    ('Work',     'Design review',         interval '9 hours',           interval '1 hour',     'Overlaps the standup on purpose.'),
    ('Personal', 'Late night party',      interval '22 hours',          interval '4 hours',    'Crosses midnight.'),
    ('Health',   'Morning run',           interval '1 day 7 hours',     interval '30 minutes', NULL),
    ('Work',     'Release deadline',      interval '3 days 17 hours',   interval '0',          'Zero-length event.'),
    ('Birthday', 'Alex birthday',         interval '10 days',           interval '1 day',      'All day: ends at 00:00 the next day.'),
    ('Travel',   'Weekend in Copenhagen', interval '16 days 8 hours',   interval '2 days 12 hours', 'Multi-day event.'),
    ('Work',     'Quarterly planning with a deliberately long title for testing how the interface wraps or truncates text',
                                          interval '30 days 10 hours',  interval '6 hours',    E'Line one.\nLine two: å ä ö, emoji 🎉, quote ''test''.'),
    ('Travel',   'Summer vacation',       interval '180 days',          interval '14 days',    NULL)
) AS s (category, title, starts_at, duration, body)
JOIN calendar.category c ON lower(c.name) = lower(s.category)
WHERE NOT EXISTS (
    SELECT 1 FROM calendar.event e WHERE e.title = s.title
);

COMMIT;