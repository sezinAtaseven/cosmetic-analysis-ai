CREATE TEMP TABLE eu_allergen_stage (position integer, names text[], cas text[], ec text[]) ON COMMIT DROP;

-- GENERATED VALUES

WITH named AS (
    SELECT a.*, names.name
    FROM eu_allergen_stage a
    CROSS JOIN LATERAL unnest(a.names) AS names(name)
    WHERE NOT EXISTS (
        SELECT 1 FROM eu_function_identity i
        WHERE i.normalized_name = names.name
          AND ((cardinality(i.cas) > 0 AND cardinality(a.cas) > 0 AND NOT i.cas && a.cas)
            OR (cardinality(i.ec) > 0 AND cardinality(a.ec) > 0 AND NOT i.ec && a.ec))
    )
), unique_identity AS (
    SELECT a.position, min(i.normalized_name) AS name
    FROM eu_allergen_stage a
    JOIN eu_function_identity i ON i.cas && a.cas AND i.ec && a.ec
    WHERE cardinality(a.names) = 1 AND cardinality(a.cas) = 1 AND cardinality(a.ec) = 1
      AND i.cas = a.cas AND i.ec = a.ec
    GROUP BY a.position
    HAVING count(DISTINCT i.normalized_name) = 1
), matched AS (
    SELECT position, name FROM named
    UNION
    SELECT u.position, u.name
    FROM unique_identity u
    WHERE NOT EXISTS (SELECT 1 FROM named n WHERE n.position = u.position AND n.name = u.name)
)
INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions,
     review_status, evidence_kind, score_eligible)
SELECT m.name, tag.code, 'EU-2023-1545', 'Annex III, entry ' || m.position,
    CASE WHEN tag.code = 'POTENTIAL_ALLERGEN'
        THEN 'Temas alerjisi açısından listelenen koku bileşeni.'
        ELSE 'AB mevzuatında içerik listesinde ayrıca bildirilmesi gerekebilir.' END,
    'Bildirim eşiği ciltte kalan ürünlerde %0,001, durulananlarda %0,01 üzeridir. Eşik, güvenli kullanım sınırı değildir.',
    'REVIEWED', CASE WHEN tag.code = 'POTENTIAL_ALLERGEN' THEN 'SCIENTIFIC' ELSE 'REGULATORY' END, true
FROM matched m
CROSS JOIN (VALUES ('POTENTIAL_ALLERGEN'), ('REGULATORY_RESTRICTION')) AS tag(code);
