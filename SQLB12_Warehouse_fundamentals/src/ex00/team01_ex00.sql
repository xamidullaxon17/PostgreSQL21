SELECT 
    COALESCE(u.name, 'not defined') AS name,
    COALESCE(u.lastname, 'not defined') AS lastname,
    t1.type,
    t1.volume,
    COALESCE(c.name, 'not defined') AS currency_name,
    COALESCE(curr_rate.rate_to_usd, 1) AS last_rate_to_usd,
    t1.volume::numeric * COALESCE(curr_rate.rate_to_usd, 1) AS total_volume_in_usd
FROM (
    SELECT user_id, type, currency_id, SUM(money) AS volume
    FROM balance
    GROUP BY user_id, type, currency_id
) AS t1
FULL JOIN "user" u ON u.id = t1.user_id
FULL JOIN (
    SELECT id, name, MAX(updated) AS last_updated
    FROM currency
    GROUP BY id, name
) AS c ON c.id = t1.currency_id
LEFT JOIN currency curr_rate ON curr_rate.id = c.id AND curr_rate.updated = c.last_updated
ORDER BY name DESC, lastname ASC, type ASC;