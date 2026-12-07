WITH catalog_evidence AS (
    SELECT i.id, e.tag_code, t.category, e.evidence_kind, e.score_eligible, e.source_code
    FROM ingredient_tag_evidence e
    JOIN ingredients i ON i.id = e.ingredient_id OR i.normalized_name = e.normalized_name
    JOIN ingredient_tags t ON t.code = e.tag_code
    WHERE e.review_status = 'REVIEWED'
), stats AS (
    SELECT 'TOTAL' AS metric, count(*) AS ingredients FROM ingredients
    UNION ALL
    SELECT 'FUNCTION_EVIDENCE', count(DISTINCT id) FROM catalog_evidence WHERE evidence_kind = 'FUNCTION'
    UNION ALL
    SELECT 'SCIENTIFIC_EVIDENCE', count(DISTINCT id) FROM catalog_evidence WHERE evidence_kind = 'SCIENTIFIC'
    UNION ALL
    SELECT 'REGULATORY_EVIDENCE', count(DISTINCT id) FROM catalog_evidence WHERE evidence_kind = 'REGULATORY'
    UNION ALL
    SELECT 'SCORE_ELIGIBLE', count(DISTINCT id) FROM catalog_evidence WHERE score_eligible
    UNION ALL
    SELECT 'CATEGORY:' || t.category, count(DISTINCT e.id)
    FROM (SELECT DISTINCT category FROM ingredient_tags) t
    LEFT JOIN catalog_evidence e ON e.category = t.category GROUP BY t.category
    UNION ALL
    SELECT 'TAG:' || t.code, count(DISTINCT e.id) FROM ingredient_tags t
    LEFT JOIN catalog_evidence e ON e.tag_code = t.code GROUP BY t.code
    UNION ALL
    SELECT 'SOURCE:' || source_code, count(DISTINCT id) FROM catalog_evidence GROUP BY source_code
)
SELECT * FROM stats ORDER BY metric;
