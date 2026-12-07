ALTER TABLE ingredient_tag_evidence
    ADD COLUMN evidence_kind text NOT NULL DEFAULT 'SCIENTIFIC'
        CHECK (evidence_kind IN ('FUNCTION', 'SCIENTIFIC', 'REGULATORY')),
    ADD COLUMN score_eligible boolean NOT NULL DEFAULT true;

UPDATE ingredient_tag_evidence
SET evidence_kind = CASE WHEN tag_code = 'REGULATORY_RESTRICTION' THEN 'REGULATORY' ELSE 'FUNCTION' END
WHERE tag_code = 'REGULATORY_RESTRICTION' OR tag_code IN (
    SELECT code FROM ingredient_tags WHERE category = 'FUNCTION'
);

CREATE TABLE eu_function_identity (
    position integer PRIMARY KEY,
    normalized_name text NOT NULL,
    cas text[] NOT NULL,
    ec text[] NOT NULL
);
CREATE INDEX eu_function_identity_name_idx ON eu_function_identity (normalized_name);

CREATE TEMP TABLE eu_function_stage (position integer, code text, label text) ON COMMIT DROP;

-- GENERATED VALUES

INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions,
     review_status, evidence_kind, score_eligible)
SELECT DISTINCT ON (i.normalized_name, t.code)
    i.normalized_name, t.code, 'EU-2006-257', 'Inventory row ' || i.position,
    t.label || ' (AB kozmetik işlev envanteri).',
    '2006 yılında yayımlanan tipik formül işlevi. Klinik etki veya güncel kullanım izni göstermez.',
    'REVIEWED', 'FUNCTION',
    t.code IN ('MOISTURIZING', 'HUMECTANT', 'ANTIOXIDANT', 'EMOLLIENT', 'SOOTHING')
    AND NOT EXISTS (
        SELECT 1 FROM ingredient_tag_evidence existing
        WHERE existing.normalized_name = i.normalized_name
          AND existing.review_status = 'REVIEWED' AND existing.score_eligible
    )
FROM eu_function_stage t
JOIN eu_function_identity i ON i.position = t.position
ORDER BY i.normalized_name, t.code, i.position;
