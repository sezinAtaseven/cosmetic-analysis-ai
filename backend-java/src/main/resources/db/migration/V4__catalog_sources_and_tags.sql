CREATE TABLE catalog_sources (
    code text PRIMARY KEY,
    title text NOT NULL,
    source_url text NOT NULL,
    release text NOT NULL,
    reuse_url text NOT NULL
);

CREATE TABLE ingredient_source_entries (
    source_code text NOT NULL REFERENCES catalog_sources (code),
    entry_number integer NOT NULL CHECK (entry_number > 0),
    ingredient_id bigint NOT NULL REFERENCES ingredients (id),
    published_name text NOT NULL,
    PRIMARY KEY (source_code, entry_number)
);

CREATE INDEX ingredient_source_entries_ingredient_idx ON ingredient_source_entries (ingredient_id);

CREATE TABLE ingredient_tags (
    code text PRIMARY KEY,
    category text NOT NULL CHECK (category IN ('BENEFIT', 'CONCERN', 'FUNCTION'))
);

INSERT INTO ingredient_tags (code, category) VALUES
    ('MOISTURIZING', 'BENEFIT'), ('HUMECTANT', 'BENEFIT'), ('ANTIOXIDANT', 'BENEFIT'),
    ('BARRIER_SUPPORT', 'BENEFIT'), ('EMOLLIENT', 'BENEFIT'), ('SOOTHING', 'BENEFIT'),
    ('ENDOCRINE_CONCERN', 'CONCERN'), ('CARCINOGENICITY', 'CONCERN'),
    ('POTENTIAL_ALLERGEN', 'CONCERN'), ('IRRITATION', 'CONCERN'),
    ('HARSH_SURFACTANT', 'CONCERN'), ('TOXICOLOGY_CONCERN', 'CONCERN'),
    ('REGULATORY_RESTRICTION', 'CONCERN'),
    ('SOLVENT', 'FUNCTION'), ('CARRIER', 'FUNCTION'), ('EMULSIFIER', 'FUNCTION'),
    ('THICKENER', 'FUNCTION'), ('PRESERVATIVE', 'FUNCTION'),
    ('PH_ADJUSTER', 'FUNCTION'), ('COLORANT', 'FUNCTION');

CREATE TABLE ingredient_tag_evidence (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ingredient_id bigint NOT NULL REFERENCES ingredients (id),
    tag_code text NOT NULL REFERENCES ingredient_tags (code),
    source_code text NOT NULL REFERENCES catalog_sources (code),
    citation text NOT NULL CHECK (btrim(citation) <> ''),
    explanation text NOT NULL CHECK (btrim(explanation) <> ''),
    use_conditions text NOT NULL DEFAULT '',
    review_status text NOT NULL CHECK (review_status IN ('PENDING', 'REVIEWED')),
    UNIQUE (ingredient_id, tag_code, source_code, citation)
);

CREATE INDEX ingredient_tag_evidence_ingredient_idx ON ingredient_tag_evidence (ingredient_id);
