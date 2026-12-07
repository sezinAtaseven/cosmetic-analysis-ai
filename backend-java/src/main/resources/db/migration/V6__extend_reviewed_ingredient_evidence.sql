INSERT INTO catalog_sources (code, title, source_url, release, reuse_url) VALUES
    ('EU-2024-996', 'EU cosmetics regulation amendment',
        'https://eur-lex.europa.eu/eli/reg/2024/996/oj/eng', '2024/996',
        'https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en'),
    ('SCCS-1641-22', 'SCCS opinion on genistein and daidzein',
        'https://health.ec.europa.eu/publications/genistein-and-daidzein_en', 'SCCS/1641/22',
        'https://commission.europa.eu/legal-notice_en'),
    ('ECHA-ANXV-29', 'ECHA: EU cosmetics preservatives, 2-phenoxyethanol',
        'https://echa.europa.eu/cosmetics-preservatives/-/legislationlist/substance/external/100.004.173',
        'Annex V, entry 29', 'https://echa.europa.eu/legal-notice'),
    ('CIR-PANTHENOL', 'CIR: Safety Assessment of Panthenol and Derivatives',
        'https://pubmed.ncbi.nlm.nih.gov/36177798/', 'Published 2022',
        'https://www.cir-safety.org/terms-of-use'),
    ('CIR-TOCOPHEROL', 'CIR: Safety Assessment of Tocopherols and Tocotrienols',
        'https://www.cir-safety.org/sites/default/files/tocoph032014FR.pdf', '2014 final report',
        'https://www.cir-safety.org/terms-of-use');

INSERT INTO ingredient_tag_evidence
    (normalized_name, tag_code, source_code, citation, explanation, use_conditions, review_status)
VALUES
    ('genistein', 'ENDOCRINE_CONCERN', 'SCCS-1641-22', 'Conclusion, question 1',
        'SCCS, bu fitoöstrojeni potansiyel endokrin etkileri açısından inceler.',
        'Görüş, genisteinin aglikon formunu ve incelenen konsantrasyonu kapsar.', 'REVIEWED'),
    ('genistein', 'REGULATORY_RESTRICTION', 'EU-2024-996', 'Annex III, entry 373',
        'AB mevzuatında bitmiş ürün için bir konsantrasyon sınırı vardır.', 'Üst sınır %0,007.', 'REVIEWED'),
    ('daidzein', 'ENDOCRINE_CONCERN', 'SCCS-1641-22', 'Conclusion, question 1',
        'SCCS, bu fitoöstrojeni potansiyel endokrin etkileri açısından inceler.',
        'Görüş, daidzeinin aglikon formunu ve incelenen konsantrasyonu kapsar.', 'REVIEWED'),
    ('daidzein', 'REGULATORY_RESTRICTION', 'EU-2024-996', 'Annex III, entry 374',
        'AB mevzuatında bitmiş ürün için bir konsantrasyon sınırı vardır.', 'Üst sınır %0,02.', 'REVIEWED'),
    ('kojic acid', 'REGULATORY_RESTRICTION', 'EU-2024-996', 'Annex III, entry 375',
        'AB mevzuatı, ürün türünü ve konsantrasyonu sınırlar.',
        'Yüz ve el ürünlerinde bitmiş ürün için üst sınır %1.', 'REVIEWED'),
    ('phenoxyethanol', 'PRESERVATIVE', 'ECHA-ANXV-29', 'Annex V, entry 29',
        'Kozmetik formüllerde koruyucu olarak kullanılır.', 'AB koruyucu listesinde üst sınır %1.', 'REVIEWED'),
    ('panthenol', 'HUMECTANT', 'CIR-PANTHENOL', 'Abstract, cosmetic functions',
        'Pantenol kozmetik formüllerde nem tutucu olarak kullanılır.', '', 'REVIEWED'),
    ('panthenol', 'SOLVENT', 'CIR-PANTHENOL', 'Abstract, cosmetic functions',
        'Pantenol formülde çözücü işlevi de görebilir.', '', 'REVIEWED'),
    ('tocopherol', 'ANTIOXIDANT', 'CIR-TOCOPHEROL', 'Toxicokinetics, antioxidant properties',
        'Tokoferol, yağda çözünen antioksidan özelliğe sahiptir.', '', 'REVIEWED');

INSERT INTO reviewed_ingredient_aliases VALUES
    ('eau', 'aqua', 'PUBCHEM-WATER'),
    ('aqua/water', 'aqua', 'PUBCHEM-WATER'),
    ('aqua/water/eau', 'aqua', 'PUBCHEM-WATER'),
    ('2-phenoxyethanol', 'phenoxyethanol', 'ECHA-ANXV-29');
