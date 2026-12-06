CREATE TABLE ingredients (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inci_name text NOT NULL CHECK (btrim(inci_name) <> ''),
    normalized_name text NOT NULL UNIQUE CHECK (btrim(normalized_name) <> ''),
    source_ref text NOT NULL CHECK (btrim(source_ref) <> '')
);

CREATE TABLE ingredient_aliases (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ingredient_id bigint NOT NULL REFERENCES ingredients (id) ON DELETE CASCADE,
    alias text NOT NULL CHECK (btrim(alias) <> ''),
    normalized_alias text NOT NULL UNIQUE CHECK (btrim(normalized_alias) <> '')
);

CREATE INDEX ingredient_aliases_ingredient_idx ON ingredient_aliases (ingredient_id);

CREATE TABLE products (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    brand text NOT NULL CHECK (btrim(brand) <> ''),
    name text NOT NULL CHECK (btrim(name) <> ''),
    category text NOT NULL CHECK (btrim(category) <> ''),
    source_ref text NOT NULL CHECK (btrim(source_ref) <> ''),
    CONSTRAINT products_catalog_identity_uk UNIQUE (brand, name, category)
);

CREATE TABLE product_ingredients (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id bigint NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    ingredient_id bigint NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    label_position integer NOT NULL CHECK (label_position > 0),
    CONSTRAINT product_ingredients_position_uk UNIQUE (product_id, label_position)
);

CREATE INDEX product_ingredients_ingredient_idx ON product_ingredients (ingredient_id);
