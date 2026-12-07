CREATE TEMP TABLE eu_clp_stage (
    ref text, cas text, ec text, hazard text, tag text, limits text, notes text
) ON COMMIT DROP;

-- GENERATED VALUES

WITH identities AS (
    SELECT cas[1] AS cas, ec[1] AS ec, min(normalized_name) AS name
    FROM eu_function_identity
    WHERE cardinality(cas) = 1 AND cardinality(ec) = 1
    GROUP BY cas[1], ec[1]
    HAVING count(DISTINCT normalized_name) = 1
), consistent AS (
    SELECT p.*, i.name FROM eu_clp_stage p
    JOIN identities i ON i.cas = p.cas AND i.ec = p.ec
    WHERE NOT EXISTS (
        SELECT 1 FROM eu_function_identity conflicting
        WHERE conflicting.normalized_name = i.name
          AND ((cardinality(conflicting.cas) > 0 AND NOT p.cas = ANY(conflicting.cas))
            OR (cardinality(conflicting.ec) > 0 AND NOT p.ec = ANY(conflicting.ec)))
    )
)
INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions,
     review_status, evidence_kind, score_eligible)
SELECT DISTINCT ON (p.name, p.tag, p.ref, p.hazard)
    p.name, p.tag, 'EU-CLP-20250901', 'Annex VI, index ' || p.ref || ', ' || p.hazard,
    'Maddenin uyumlaştırılmış tehlike sınıfı: ' || p.hazard || '.',
    'Bu sınıflandırma maddeye aittir; bitmiş kozmetik ürünün kullanım riski bilinmiyor.'
      || CASE WHEN p.limits = '' THEN '' ELSE ' Kaynak sınırları: ' || p.limits END
      || CASE WHEN p.notes = '' THEN '' ELSE ' Ek notlar: ' || p.notes END,
    'REVIEWED', 'SCIENTIFIC', false
FROM consistent p
ORDER BY p.name, p.tag, p.ref, p.hazard, p.limits, p.notes;
