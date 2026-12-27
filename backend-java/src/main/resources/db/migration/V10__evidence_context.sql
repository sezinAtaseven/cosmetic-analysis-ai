-- Local record date, not a claim that the publication was revised today.
ALTER TABLE ingredient_tag_evidence
    ADD COLUMN updated_on date NOT NULL DEFAULT CURRENT_DATE,
    ADD COLUMN evidence_level text NOT NULL DEFAULT 'DESCRIPTIVE'
        CHECK (evidence_level IN ('DESCRIPTIVE', 'EXPERT', 'REGULATION', 'HARMONISED')),
    ADD COLUMN concern_level text NOT NULL DEFAULT 'UNKNOWN'
        CHECK (concern_level IN ('HIGH', 'CAUTION', 'LOW', 'UNKNOWN'));

UPDATE ingredient_tag_evidence e SET
    evidence_level = CASE
        WHEN source_code = 'EU-CLP-20250901' THEN 'HARMONISED'
        WHEN evidence_kind = 'REGULATORY' THEN 'REGULATION'
        WHEN source_code LIKE 'SCCS-%' OR source_code LIKE 'CIR-%' THEN 'EXPERT'
        ELSE 'DESCRIPTIVE' END,
    concern_level = CASE
        WHEN source_code = 'EU-CLP-20250901' AND citation ~ ', H350i?$' THEN 'HIGH'
        WHEN t.category = 'CONCERN' THEN 'CAUTION'
        ELSE 'UNKNOWN' END
FROM ingredient_tags t WHERE e.tag_code = t.code AND e.review_status = 'REVIEWED';

INSERT INTO catalog_sources (code, title, source_url, release, reuse_url) VALUES
    ('CIR-31840548', 'Safety Assessment of Glycerin as Used in Cosmetics',
     'https://pubmed.ncbi.nlm.nih.gov/31840548/', 'PMID 31840548', 'https://pubmed.ncbi.nlm.nih.gov/disclaimer/'),
    ('EU-2021-1902', 'Commission Regulation (EU) 2021/1902',
     'https://eur-lex.europa.eu/eli/reg/2021/1902/oj/eng', '2021/1902',
     'https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en');

INSERT INTO ingredient_tags (code, category) VALUES
    ('ASSESSED_USE', 'FUNCTION'), ('PROHIBITED', 'CONCERN');

INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions,
     review_status, evidence_kind, score_eligible, evidence_level, concern_level)
VALUES
    ('glycerin', 'ASSESSED_USE', 'CIR-31840548', 'Abstract, conclusion',
     'Uzman paneli gliserini incelediği kullanım biçimleri ve oranlarında güvenli buldu.',
     'Değerlendirme rapordaki koşullarla sınırlı. Bu ürünün içindeki oran bilinmiyor.',
     'REVIEWED', 'SCIENTIFIC', false, 'EXPERT', 'LOW'),
    ('butylphenyl methylpropional', 'PROHIBITED', 'EU-2021-1902', 'Annex II, 1666, CAS 80-54-6',
     'AB kozmetik mevzuatında yasaklı maddeler listesine eklendi.',
     'AB kozmetik ürünleri için 1 Mart 2022 itibarıyla geçerli. Etiketteki adı doğrula.',
     'REVIEWED', 'REGULATORY', false, 'REGULATION', 'HIGH');
