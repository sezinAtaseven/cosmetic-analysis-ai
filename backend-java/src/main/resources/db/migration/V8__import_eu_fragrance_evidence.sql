CREATE TEMP TABLE eu_allergen_stage (position integer, names text[], cas text[], ec text[]) ON COMMIT DROP;

INSERT INTO catalog_sources (code, title, source_url, release, reuse_url) VALUES
    ('EU-2023-1545', 'EU fragrance allergen labelling amendment', 'https://eur-lex.europa.eu/eli/reg/2023/1545/oj/eng', '2023/1545', 'https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en');
INSERT INTO eu_allergen_stage (position, names, cas, ec) VALUES
    (45, ARRAY['benzyl alcohol']::text[], ARRAY['100-51-6']::text[], ARRAY['202-859-9']::text[]),
    (46, ARRAY['6-methyl coumarin']::text[], ARRAY['92-48-8']::text[], ARRAY['202-158-8']::text[]),
    (70, ARRAY['citral']::text[], ARRAY['5392-40-5']::text[], ARRAY['226-394-6']::text[]),
    (73, ARRAY['isoeugenol']::text[], ARRAY['97-54-1']::text[], ARRAY['202-590-7']::text[]),
    (86, ARRAY['citronellol']::text[], ARRAY['106-22-9','26489-01-0']::text[], ARRAY['203-375-0','247-737-6']::text[]),
    (88, ARRAY['limonene']::text[], ARRAY['138-86-3','7705-14-8']::text[], ARRAY['205-341-0','231-732-0']::text[]),
    (109, ARRAY['pinus mugo leaf oil','pinus mugo twig leaf extract','pinus mugo twig oil']::text[], ARRAY['90082-72-7']::text[], ARRAY['290-163-6']::text[]),
    (114, ARRAY['pinus pumila needle extract','pinus pumila twig leaf extract','pinus pumila twig leaf oil']::text[], ARRAY['97676-05-6']::text[], ARRAY['307-681-6']::text[]),
    (122, ARRAY['cedrus atlantica bark extract','cedrus atlantica bark oil','cedrus atlantica bark water','cedrus atlantica leaf extract','cedrus atlantica wood extract','cedrus atlantica wood oil']::text[], ARRAY['8023-85-6','92201-55-3']::text[], ARRAY['295-985-9']::text[]),
    (124, ARRAY['turpentine']::text[], ARRAY['8006-64-2','8052-14-0','9005-90-7']::text[], ARRAY['232-350-7','232-688-5']::text[]),
    (131, ARRAY['alpha-terpinene']::text[], ARRAY['99-86-5']::text[], ARRAY['202-795-1']::text[]),
    (133, ARRAY['terpinolene']::text[], ARRAY['586-62-9']::text[], ARRAY['209-578-0']::text[]),
    (154, ARRAY['myroxylon balsamum pereirae balsam extract','myroxylon balsamum pereirae balsam oil','myroxylon pereirae oil','myroxylon pereirae resin','myroxylon pereirae resin extract']::text[], ARRAY['8007-00-9']::text[], ARRAY['232-352-8']::text[]),
    (157, ARRAY['alpha-damascone','cis-rose ketone 1']::text[], ARRAY['23726-94-5','43052-87-5']::text[], ARRAY['245-845-8']::text[]),
    (175, ARRAY['3-propylidenephthalide']::text[], ARRAY['17369-59-4']::text[], ARRAY['241-402-8']::text[]),
    (196, ARRAY['lippia citriodora absolute']::text[], ARRAY['8024-12-2','85116-63-8']::text[], ARRAY['285-515-0']::text[]),
    (324, ARRAY['methyl salicylate']::text[], ARRAY['119-36-8']::text[], ARRAY['204-317-7']::text[]),
    (327, ARRAY['acetyl cedrene']::text[], ARRAY['32388-55-9']::text[], ARRAY['251-020-3']::text[]),
    (328, ARRAY['amyl salicylate']::text[], ARRAY['2050-08-0']::text[], ARRAY['218-080-2']::text[]),
    (329, ARRAY['anethole']::text[], ARRAY['104-46-1','4180-23-8']::text[], ARRAY['203-205-5','224-052-0']::text[]),
    (330, ARRAY['benzaldehyde']::text[], ARRAY['100-52-7']::text[], ARRAY['202-860-4']::text[]),
    (331, ARRAY['camphor']::text[], ARRAY['21368-68-3','464-48-2','464-49-3','76-22-2']::text[], ARRAY['200-945-0','207-354-7','207-355-2','244-350-4']::text[]),
    (332, ARRAY['beta-caryophyllene']::text[], ARRAY['87-44-5']::text[], ARRAY['201-746-1']::text[]),
    (333, ARRAY['carvone']::text[], ARRAY['2244-16-8','6485-40-1','99-49-0']::text[], ARRAY['202-759-5','218-827-2','229-352-5']::text[]),
    (334, ARRAY['dimethyl phenethyl acetate']::text[], ARRAY['151-05-3']::text[], ARRAY['205-781-3']::text[]),
    (335, ARRAY['hexadecanolactone']::text[], ARRAY['109-29-5']::text[], ARRAY['203-662-0']::text[]),
    (336, ARRAY['hexamethylindanopyran']::text[], ARRAY['1222-05-5']::text[], ARRAY['214-946-9']::text[]),
    (337, ARRAY['linalyl acetate']::text[], ARRAY['115-95-7']::text[], ARRAY['204-116-4']::text[]),
    (338, ARRAY['menthol']::text[], ARRAY['1490-04-6','15356-60-2','2216-51-5','89-78-1']::text[], ARRAY['201-939-0','216-074-4','218-690-9','239-387-8']::text[]),
    (339, ARRAY['trimethylcyclopentenyl methylisopentenol']::text[], ARRAY['67801-20-1']::text[], ARRAY['267-140-4']::text[]),
    (340, ARRAY['salicylaldehyde']::text[], ARRAY['90-02-8']::text[], ARRAY['201-961-0']::text[]),
    (341, ARRAY['santalol']::text[], ARRAY['11031-45-1','115-71-9','77-42-9']::text[], ARRAY['201-027-2','204-102-8','234-262-4']::text[]),
    (342, ARRAY['sclareol']::text[], ARRAY['515-03-7']::text[], ARRAY['208-194-0']::text[]),
    (343, ARRAY['terpineol']::text[], ARRAY['138-87-4','586-81-2','8000-41-7','98-55-5']::text[], ARRAY['202-680-6','205-342-6','209-584-3','232-268-1']::text[]),
    (344, ARRAY['tetramethyl acetyloctahydronaphthalenes']::text[], ARRAY['54464-57-2','54464-59-4','68155-66-8','68155-67-9']::text[], ARRAY['259-174-3','259-175-9','268-978-3','268-979-9']::text[]),
    (345, ARRAY['trimethylbenzenepropanol']::text[], ARRAY['103694-68-4']::text[], ARRAY['403-140-4']::text[]),
    (346, ARRAY['vanillin']::text[], ARRAY['121-33-5']::text[], ARRAY['204-465-2']::text[]),
    (347, ARRAY['cananga odorata flower extract','cananga odorata flower oil']::text[], ARRAY['68606-83-7','8006-81-3','83863-30-3','93686-30-7']::text[], ARRAY['281-092-1','297-681-1']::text[]),
    (348, ARRAY['cinnamomum cassia leaf oil']::text[], ARRAY['8007-80-5','84961-46-6']::text[], ARRAY['284-635-0']::text[]),
    (349, ARRAY['cinnamomum zeylanicum bark oil']::text[], ARRAY['8015-91-6','84649-98-9']::text[], ARRAY['283-479-0']::text[]),
    (350, ARRAY['citrus aurantium amara flower oil']::text[], ARRAY['72968-50-4']::text[], ARRAY['277-143-2']::text[]),
    (351, ARRAY['citrus aurantium amara peel oil']::text[], ARRAY['68916-04-1','72968-50-4']::text[], ARRAY['277-143-2']::text[]),
    (352, ARRAY['citrus aurantium bergamia peel oil']::text[], ARRAY['68648-33-9','8007-75-8','85049-52-1','89957-91-5']::text[], ARRAY['289-612-9','616-915-9']::text[]),
    (353, ARRAY['citrus limon peel oil']::text[], ARRAY['8008-56-8','84929-31-7']::text[], ARRAY['284-515-8']::text[]),
    (354, ARRAY['cymbopogon schoenanthus oil']::text[], ARRAY['8007-02-1','89998-16-3']::text[], ARRAY['289-754-1']::text[]),
    (355, ARRAY['eucalyptus globulus leaf oil']::text[], ARRAY['8000-48-4','97926-40-4']::text[], ARRAY['308-257-3','616-775-9']::text[]),
    (356, ARRAY['eugenia caryophyllus leaf oil']::text[], ARRAY['8000-34-8','8015-97-2','84961-50-2']::text[], ARRAY['284-638-7','616-772-2']::text[]),
    (357, ARRAY['jasminum grandiflorum flower extract','jasminum officinale flower extract','jasminum officinale oil']::text[], ARRAY['8022-96-6','8024-43-9','84776-64-7','90045-94-6']::text[], ARRAY['283-993-5','289-960-1']::text[]),
    (358, ARRAY['juniperus virginiana oil','juniperus virginiana wood oil']::text[], ARRAY['8000-27-9','85085-41-2']::text[], ARRAY['285-370-3']::text[]),
    (359, ARRAY['laurus nobilis leaf oil']::text[], ARRAY['8002-41-3','8007-48-5','84603-73-6']::text[], ARRAY['283-272-5']::text[]),
    (360, ARRAY['lavandula hybrida extract','lavandula hybrida flower extract','lavandula hybrida oil']::text[], ARRAY['8022-15-9','91722-69-9','92623-76-2','93455-96-0','93455-97-1']::text[], ARRAY['294-470-6','296-408-3']::text[]),
    (361, ARRAY['mentha piperita oil']::text[], ARRAY['8006-90-4','84082-70-2']::text[], ARRAY['282-015-4']::text[]),
    (362, ARRAY['mentha viridis leaf oil']::text[], ARRAY['8008-79-5','84696-51-5']::text[], ARRAY['283-656-2','616-927-4']::text[]),
    (363, ARRAY['narcissus poeticus extract']::text[], ARRAY['68917-12-4','90064-26-9']::text[], ARRAY['290-087-3']::text[]),
    (364, ARRAY['pelargonium graveolens flower oil']::text[], ARRAY['8000-46-2','90082-51-2']::text[], ARRAY['290-140-0']::text[]),
    (365, ARRAY['pogostemon cablin oil']::text[], ARRAY['8014-09-3','84238-39-1']::text[], ARRAY['282-493-4']::text[]),
    (366, ARRAY['rosa damascena flower extract','rosa damascena flower oil']::text[], ARRAY['8007-01-0','90106-38-0']::text[], ARRAY['290-260-3']::text[]),
    (367, ARRAY['santalum album oil']::text[], ARRAY['8006-87-9','84787-70-2']::text[], ARRAY['284-111-1']::text[]),
    (368, ARRAY['eugenyl acetate']::text[], ARRAY['93-28-7']::text[], ARRAY['202-235-6']::text[]),
    (369, ARRAY['geranyl acetate']::text[], ARRAY['105-87-3']::text[], ARRAY['203-341-5']::text[]),
    (370, ARRAY['isoeugenyl acetate']::text[], ARRAY['93-29-8']::text[], ARRAY['202-236-1']::text[]),
    (371, ARRAY['pinene']::text[], ARRAY['127-91-3','18172-67-3','7785-70-8','80-56-8']::text[], ARRAY['201-291-9','204-872-5','232-087-8','242-060-2']::text[]);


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
