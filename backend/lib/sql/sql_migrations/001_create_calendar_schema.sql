-- Calendar schema for PostgreSQL 11+
CREATE SCHEMA calendar;

CREATE TABLE calendar.category (
    id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name   text NOT NULL,
    color  char(7) NOT NULL DEFAULT '#3B82F6',

    CONSTRAINT category_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT category_color_hex      CHECK (color ~ '^#[0-9A-Fa-f]{6}$')
);

-- Category names are unique regardless of case ("Work" = "work")
CREATE UNIQUE INDEX category_name_unique ON calendar.category (lower(name));

CREATE TABLE calendar.event (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER NOT NULL,
    title       text NOT NULL,
    date_start  timestamptz NOT NULL,
    date_end    timestamptz NOT NULL,
    body        text,
    createdat   timestamptz NOT NULL DEFAULT now(),
    updatedat   timestamptz NOT NULL DEFAULT now(),

    -- A category that still has events cannot be deleted
    CONSTRAINT event_category_fk FOREIGN KEY (category_id)
        REFERENCES calendar.category (id) ON DELETE RESTRICT,
    CONSTRAINT event_title_not_blank CHECK (btrim(title) <> ''),
    CONSTRAINT event_dates_in_order  CHECK (date_end >= date_start)
);

-- Keeps createdat unchanged and refreshes updatedat on every update
CREATE FUNCTION calendar.set_event_timestamps()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.createdat := OLD.createdat;
    NEW.updatedat := now();
    RETURN NEW;
END;
$$;

CREATE TRIGGER event_set_timestamps
    BEFORE UPDATE ON calendar.event
    FOR EACH ROW
    EXECUTE FUNCTION calendar.set_event_timestamps();