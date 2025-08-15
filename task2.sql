-- Task 2: Формує місячну статистику по вакансіях: кількість унікальних кандидатів, резюме з sent_at, контракти, відмови, дзвінки та інтерв’ю;
-- діапазон дат визначається автоматично відносно останньої дати у таблиці early_statuses. Приклад агрегатів з COUNT, CASE та LEFT JOIN.

SELECT
    v.id AS vacancy_id,
    v.title AS vacancy_title,
    DATE_FORMAT(period.month_start, '%Y-%m') AS month,
    
    COUNT(DISTINCT CASE 
        WHEN es.type_id IN (1, 3, 4, 10, 11, 12, 14, 19) 
        THEN es.user_uid 
    END) AS total_candidates,

    COUNT(DISTINCT CASE 
        WHEN r.sent_at IS NOT NULL 
        THEN r.id 
    END) AS resumes_sent,

    COUNT(CASE WHEN es.type_id = 10 THEN 1 END) AS contracts,

    COUNT(CASE WHEN es.type_id = 11 THEN 1 END) AS rejections,

    COUNT(CASE WHEN es.type_id = 2 THEN 1 END) AS calls,

    COUNT(CASE WHEN es.type_id IN (12, 14) THEN 1 END) AS interviews
FROM vacancies v

CROSS JOIN (
    SELECT 
        DATE_FORMAT(MAX(creation_date), '%Y-%m-01') AS month_start,
        LAST_DAY(MAX(creation_date)) + INTERVAL 1 DAY AS month_end
    FROM early_statuses
) AS period

LEFT JOIN early_statuses es
    ON es.vacancy_id = v.id
    AND es.creation_date >= period.month_start
    AND es.creation_date <  period.month_end

LEFT JOIN resumes r
    ON r.vacancy_id = v.id
    AND r.sent_at >= period.month_start
    AND r.sent_at <  period.month_end

GROUP BY v.id, v.title, period.month_start
ORDER BY v.id;
