
-- Task 5: Нагадування на сьогодні для hr Alice (hr_id = 1) з використанням CTE для доступу

WITH accessible_reminders AS (
    SELECT entity_id AS reminder_id
    FROM access
    WHERE entity_type = 'reminder'
      AND hr_id = 1
      AND right_code = 'Read'
)
SELECT
    r.id AS reminder_id,
    r.remdate,
    r.candidate_id,
    c.full_name,
    IFNULL(r.note,'') AS note
FROM reminders r
JOIN accessible_reminders ar ON r.id = ar.reminder_id
JOIN candidates c ON r.candidate_id = c.id
WHERE r.hr_id = 1
  AND r.remdate >= CURDATE()
  AND r.remdate < CURDATE() + INTERVAL 1 DAY
ORDER BY r.remdate;


-- Запити для тесту
INSERT INTO reminders (hr_id, candidate_id, remdate, note)
VALUES 
(1, 1, NOW(), 'Тестове нагадування для John Doe');

INSERT INTO access (entity_type, entity_id, hr_id, right_code)
VALUES ('reminder', LAST_INSERT_ID(), 1, 'Read');

DELETE FROM reminders
WHERE hr_id = 1
  AND remdate >= CURDATE()
  AND remdate < CURDATE() + INTERVAL 1 DAY
  AND note = 'Тестове нагадування для John Doe';

DELETE FROM access
WHERE entity_type = 'reminder'
  AND hr_id = 1
  AND right_code = 'Read'
  AND entity_id NOT IN (SELECT id FROM reminders);