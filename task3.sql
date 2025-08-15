-- Task 3: Створена тимчасова таблиця kpi_table; вставка данних за вчорашній день в таблицю;
-- підраховуються метрики відносно вимог; виводяться hr-и, навіть якщо за вчора не було ніяких подій.
-- Демонструє підрахунок метрик за інтервал і роботу з тимчасовою таблицею.

CREATE TEMPORARY TABLE kpi_table (
    day_date DATE,
    hr_id INT,
    leads_created INT,
    statuses_added INT,
    resumes_prepared INT,
    resumes_sent INT,
    calls_made INT,
    contracts_signed INT
);

INSERT INTO kpi_table(day_date, hr_id, leads_created, statuses_added, resumes_prepared, resumes_sent, calls_made, contracts_signed)
SELECT
    CURDATE() - INTERVAL 1 DAY AS day_date,
    u.id AS hr_id,
    
    COUNT(CASE WHEN es.type_id = 1 THEN 1 END) AS leads_created,
    
    COUNT(CASE WHEN es.type_id <> 1 THEN 1 END) AS statuses_added,
  
    COUNT(CASE WHEN es.type_id = 3 THEN 1 END) AS resumes_prepared,
    
    COUNT(r.id) AS resumes_sent,
    
    COUNT(CASE WHEN es.type_id = 2 THEN 1 END) AS calls_made,
    
    COUNT(CASE WHEN es.type_id = 10 THEN 1 END) AS contracts_signed

FROM aspnetusers u

LEFT JOIN early_statuses es
    ON es.created_by = u.id
    AND es.creation_date >= CURDATE() - INTERVAL 1 DAY
    AND es.creation_date < CURDATE()

LEFT JOIN resumes r
    ON r.sent_by = u.id
    AND r.sent_at >= CURDATE() - INTERVAL 1 DAY
    AND r.sent_at < CURDATE()
    AND r.sent_at IS NOT NULL

GROUP BY u.id;


-- Запити для тесту

SELECT * FROM kpi_table;

INSERT INTO kpi_table (day_date, hr_id, leads_created, statuses_added, resumes_prepared, resumes_sent, calls_made, contracts_signed)
VALUES (
    CURDATE() - INTERVAL 1 DAY, -- вчорашня дата
    1,                          -- HR Alice
    3,                          -- leads_created
    5,                          -- statuses_added
    2,                          -- resumes_prepared
    1,                          -- resumes_sent
    2,                          -- calls_made
    1                           -- contracts_signed
);

DELETE FROM kpi_table
WHERE day_date = CURDATE() - INTERVAL 1 DAY
  AND hr_id = 1;
