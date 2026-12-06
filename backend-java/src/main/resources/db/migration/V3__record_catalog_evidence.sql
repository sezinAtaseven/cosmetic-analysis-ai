ALTER TABLE ingredients
    ADD COLUMN source_status text NOT NULL DEFAULT 'UNVERIFIED'
        CHECK (source_status IN ('UNVERIFIED', 'VERIFIED')),
    ADD COLUMN reported_functions jsonb NOT NULL DEFAULT '[]'::jsonb
        CHECK (jsonb_typeof(reported_functions) = 'array');

ALTER TABLE products
    ADD COLUMN source_status text NOT NULL DEFAULT 'UNVERIFIED'
        CHECK (source_status IN ('UNVERIFIED', 'VERIFIED'));
