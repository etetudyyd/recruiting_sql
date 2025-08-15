-- Task 4: Оновлення лічильників навичок skill_variants.cnt за кількістю унікальних кандидатів
-- Демонструє використання UPDATE через JOIN на підзапит з GROUP BY.

UPDATE skill_variants sv
JOIN (
    SELECT 
        cs.variant_id,
        COUNT(DISTINCT cs.candidate_id) AS candidate_count
    FROM candidate_skills cs
    GROUP BY cs.variant_id
) AS counts
ON sv.id = counts.variant_id
SET sv.cnt = counts.candidate_count;


-- Запити для тесту
UPDATE skill_variants
SET cnt = 0;