ALTER TABLE ingredient_tag_evidence
    ALTER COLUMN ingredient_id DROP NOT NULL,
    ADD COLUMN normalized_name text,
    ADD CONSTRAINT ingredient_evidence_target_ck CHECK (
        (ingredient_id IS NULL) <> (normalized_name IS NULL)
    );

CREATE UNIQUE INDEX ingredient_tag_evidence_name_uk ON ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation) WHERE normalized_name IS NOT NULL;

INSERT INTO catalog_sources (code, title, source_url, release, reuse_url) VALUES
    ('PUBCHEM-WATER', 'PubChem: Water', 'https://pubchem.ncbi.nlm.nih.gov/compound/962',
        'CID 962', 'https://pubchem.ncbi.nlm.nih.gov/docs/data-sources'),
    ('CIR-GLYCERIN', 'CIR: Safety Assessment of Glycerin as Used in Cosmetics',
        'https://www.cir-safety.org/sites/default/files/glycer_122014_FR.pdf', '2015 final report',
        'https://www.cir-safety.org/supplementaldoc/safety-assessment-glycerin-used-cosmetics-0'),
    ('SCCS-1557-15', 'SCCS opinion on methylisothiazolinone',
        'https://health.ec.europa.eu/publications/methylisothiazolinone-mi-p94-submission-iii-sensitisation-only_en',
        'SCCS/1557/15', 'https://commission.europa.eu/legal-notice_en'),
    ('EU-2017-1224', 'EU amendment to cosmetics regulation Annex V',
        'https://eur-lex.europa.eu/eli/reg/2017/1224/oj/eng', '2017/1224',
        'https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en');

INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions, review_status)
VALUES
    ('aqua', 'SOLVENT', 'PUBCHEM-WATER', 'Role and identifiers',
        'Su, formüldeki başka maddelerin çözünmesine yardımcı olur.', '', 'REVIEWED'),
    ('water', 'SOLVENT', 'PUBCHEM-WATER', 'Role and identifiers',
        'Su, formüldeki başka maddelerin çözünmesine yardımcı olur.', '', 'REVIEWED'),
    ('glycerin', 'HUMECTANT', 'CIR-GLYCERIN', 'Cosmetic use',
        'Gliserin su tutan bir kozmetik bileşenidir.', '', 'REVIEWED'),
    ('methylisothiazolinone', 'PRESERVATIVE', 'EU-2017-1224', 'Annex V, entry 57',
        'Kozmetik ürünlerde koruyucu işlevi vardır.', '', 'REVIEWED'),
    ('methylisothiazolinone', 'POTENTIAL_ALLERGEN', 'SCCS-1557-15', 'Sensitisation, conclusions 1–3',
        'Temas alerjisi açısından incelenmiştir. Risk kullanım koşullarına bağlıdır.',
        'Görüş, durulanan ve ciltte kalan ürünleri ayrı ele alır.', 'REVIEWED'),
    ('methylisothiazolinone', 'REGULATORY_RESTRICTION', 'EU-2017-1224', 'Annex V, entry 57',
        'AB kozmetik mevzuatı bu koruyucunun kullanımını sınırlar.',
        'Yalnızca durulanan ürünlerde, bitmiş üründe en çok %0,0015 (15 ppm).', 'REVIEWED');

CREATE TABLE reviewed_ingredient_aliases (
    normalized_alias text PRIMARY KEY,
    normalized_name text NOT NULL,
    source_code text NOT NULL REFERENCES catalog_sources (code)
);

INSERT INTO reviewed_ingredient_aliases VALUES ('glycerol', 'glycerin', 'CIR-GLYCERIN');
