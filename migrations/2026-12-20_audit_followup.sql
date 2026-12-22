-- SplitGasto 2026 — Comprobaciones de datos tras la auditoría del 2026-12-20
-- No contiene cambios destructivos: solo informes para revisar antes de migrar datos antiguos.

-- 1) Gastos con moneda distinta a la del grupo (los nuevos ya se guardan con la moneda del grupo)
SELECT e.id, e.group_id, e.currency AS expense_currency, g.currency AS group_currency, e.amount
FROM expenses e JOIN groups g ON g.id = e.group_id
WHERE COALESCE(e.currency, 'EUR') != COALESCE(g.currency, 'EUR');

-- 2) Liquidaciones con moneda distinta a la del grupo
SELECT s.id, s.group_id, s.currency AS settlement_currency, g.currency AS group_currency, s.amount
FROM settlements s JOIN groups g ON g.id = s.group_id
WHERE COALESCE(s.currency, 'EUR') != COALESCE(g.currency, 'EUR');

-- 3) Repartos exactos/porcentaje que no cuadran con el gasto (datos antiguos, antes de la validación)
SELECT e.id, e.group_id, e.split_type, e.amount, SUM(es.share_amount) AS total_split
FROM expenses e JOIN expense_splits es ON es.expense_id = e.id
WHERE e.split_type IN ('exact','percentage')
GROUP BY e.id, e.group_id, e.split_type, e.amount
HAVING (e.split_type = 'exact' AND ABS(SUM(es.share_amount) - e.amount) > 0.01)
    OR (e.split_type = 'percentage' AND ABS(SUM(es.share_amount) - 100) > 0.01);

-- 4) Grupos sin administrador (posible tras salidas de miembros antiguas)
SELECT g.id, g.name FROM groups g
WHERE NOT EXISTS (SELECT 1 FROM group_members gm WHERE gm.group_id = g.id AND gm.role = 'admin');
