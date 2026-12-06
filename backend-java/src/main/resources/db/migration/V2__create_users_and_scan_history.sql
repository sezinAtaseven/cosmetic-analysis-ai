CREATE TABLE users (
    id uuid PRIMARY KEY
);

CREATE TABLE scan_history (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    product_id bigint REFERENCES products (id) ON DELETE SET NULL,
    scanned_at timestamp with time zone NOT NULL
);

CREATE INDEX scan_history_user_time_idx ON scan_history (user_id, scanned_at DESC, id DESC);
CREATE INDEX scan_history_product_idx ON scan_history (product_id);
