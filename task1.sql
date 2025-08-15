-- Task 1: Вибираємо ліди (type_id = 1) за останній місяць з таблиці early_statuses, у яких немає пізніших статусів по цій же парі кандидат–вакансія,
-- немає надісланих резюме, та є доступ hr (id = 1) до кандидата і вакансії. Діапазон дат визначається автоматично відносно максимальної дати у даних (CTE period).
-- Демонструє анти-джойни та перевірку доступу.
-- Виводиться кандидат John Smith (candidate_id = 2).


WITH period AS (
    SELECT 
        DATE_FORMAT(MAX(creation_date), '%Y-%m-01') AS month_start,
        LAST_DAY(MAX(creation_date)) + INTERVAL 1 DAY AS month_end
    FROM early_statuses
)
SELECT 
    es.user_uid AS candidate_id,
    c.full_name,
    c.linkedin_url,
    es.vacancy_id,
    v.title AS vacancy_title,
    es.creation_date,
    es.comment_text,
    c.is_friend,
    c.is_pro
FROM early_statuses es
JOIN candidates c 
    ON es.user_uid = c.id
JOIN vacancies v 
    ON es.vacancy_id = v.id
JOIN period p
    ON es.creation_date >= p.month_start
   AND es.creation_date <  p.month_end
   
WHERE es.type_id = 1
  AND NOT EXISTS (
        SELECT 1 
        FROM early_statuses later_es
        WHERE later_es.user_uid = es.user_uid
          AND later_es.vacancy_id = es.vacancy_id
          AND later_es.creation_date > es.creation_date
    )
  AND NOT EXISTS (
        SELECT 1 
        FROM resumes r
        WHERE r.candidate_id = es.user_uid
          AND r.vacancy_id = es.vacancy_id
          AND r.sent_at IS NOT NULL
    )
  AND EXISTS (
        SELECT 1 
        FROM access a
        WHERE a.entity_type = 'candidate'
          AND a.entity_id = es.user_uid
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
  AND EXISTS (
        SELECT 1 
        FROM access a
        WHERE a.entity_type = 'vacancy'
          AND a.entity_id = es.vacancy_id
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
ORDER BY es.creation_date ASC;





SELECT 
    es.user_uid AS candidate_id,
    c.full_name,
    c.linkedin_url,
    es.vacancy_id,
    v.title AS vacancy_title,
    es.creation_date,
    es.comment_text,
    c.is_friend,
    c.is_pro
FROM 
    early_statuses es
JOIN 
    candidates c ON es.user_uid = c.id
JOIN 
    vacancies v ON es.vacancy_id = v.id
WHERE 
    es.type_id = 1
    AND es.creation_date BETWEEN '2025-03-01' AND '2025-03-31'
    AND NOT EXISTS (
        SELECT 1 FROM early_statuses later_es
        WHERE later_es.user_uid = es.user_uid
          AND later_es.vacancy_id = es.vacancy_id
          AND later_es.creation_date > es.creation_date
    )
    AND NOT EXISTS (
        SELECT 1 FROM resumes r
        WHERE r.candidate_id = es.user_uid
          AND r.vacancy_id = es.vacancy_id
          AND r.sent_at IS NOT NULL
    )
    AND EXISTS (
        SELECT 1 FROM access a
        WHERE a.entity_type = 'candidate'
          AND a.entity_id = es.user_uid
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
    AND EXISTS (
        SELECT 1 FROM access a
        WHERE a.entity_type = 'vacancy'
          AND a.entity_id = es.vacancy_id
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
ORDER BY 
    es.creation_date ASC;






































SELECT 
    es.user_uid AS candidate_id,
    c.full_name,
    c.linkedin_url,
    es.vacancy_id,
    v.title AS vacancy_title,
    es.creation_date,
    es.comment_text,
    c.is_friend,
    c.is_pro
FROM early_statuses es
JOIN candidates c 
    ON c.id = es.user_uid
JOIN vacancies v 
    ON v.id = es.vacancy_id

-- Доступ к кандидату
JOIN access ac_cand 
    ON ac_cand.entity_type = 'candidate'
    AND ac_cand.entity_id = c.id
    AND ac_cand.hr_id = 1
    AND ac_cand.right_code = 'Read'

-- Доступ к вакансии
JOIN access ac_vac 
    ON ac_vac.entity_type = 'vacancy'
    AND ac_vac.entity_id = v.id
    AND ac_vac.hr_id = 1
    AND ac_vac.right_code = 'Read'

WHERE 
    es.type_id = 1 -- Lead
    AND es.creation_date BETWEEN '2024-01-01' AND '2024-12-31'

    -- Нет более позднего статуса по тому же кандидату и вакансии
    AND NOT EXISTS (
        SELECT 1
        FROM early_statuses es2
        WHERE es2.user_uid = es.user_uid
          AND es2.vacancy_id = es.vacancy_id
          AND es2.creation_date > es.creation_date
    )

    -- Нет отправленного резюме по той же паре
    AND NOT EXISTS (
        SELECT 1
        FROM resumes r
        WHERE r.candidate_id = es.user_uid
          AND r.vacancy_id = es.vacancy_id
          AND r.sent_at IS NOT NULL
    )

ORDER BY es.creation_date ASC;


SELECT 
    es.user_uid AS candidate_id,
    c.full_name,
    c.linkedin_url,
    es.vacancy_id,
    v.title AS vacancy_title,
    es.creation_date,
    es.comment_text,
    c.is_friend,
    c.is_pro
FROM 
    early_statuses es
JOIN 
    candidates c ON es.user_uid = c.id
JOIN 
    vacancies v ON es.vacancy_id = v.id
WHERE 
    es.type_id = 1  -- Status type "Lead"
    AND es.creation_date BETWEEN :start_date AND :end_date  -- Date range parameter
    -- No later statuses for the same candidate-vacancy pair
    AND NOT EXISTS (
        SELECT 1 
        FROM early_statuses later_es
        WHERE later_es.user_uid = es.user_uid
          AND later_es.vacancy_id = es.vacancy_id
          AND later_es.creation_date > es.creation_date
    )
    -- No resumes with sent_at not null for the same candidate-vacancy pair
    AND NOT EXISTS (
        SELECT 1 
        FROM resumes r
        WHERE r.candidate_id = es.user_uid
          AND r.vacancy_id = es.vacancy_id
          AND r.sent_at IS NOT NULL
    )
    -- Candidate has read access for HR with id=1 (Alice)
    AND EXISTS (
        SELECT 1 
        FROM access a
        WHERE a.entity_type = 'candidate'
          AND a.entity_id = es.user_uid
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
    -- Vacancy has read access for HR with id=1 (Alice)
    AND EXISTS (
        SELECT 1 
        FROM access a
        WHERE a.entity_type = 'vacancy'
          AND a.entity_id = es.vacancy_id
          AND a.hr_id = 1
          AND a.right_code = 'Read'
    )
ORDER BY 
    es.creation_date ASC;
