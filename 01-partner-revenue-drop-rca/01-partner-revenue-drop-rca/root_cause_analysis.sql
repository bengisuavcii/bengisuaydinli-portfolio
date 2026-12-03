-- 1. Günlük toplam impression ve gelir trendi + önceki güne göre değişim (%)
WITH daily_summary AS (
  SELECT
    date,
    partner_id,
    SUM(ad_requests) AS total_ad_requests,
    SUM(impressions) AS total_impressions,
    SUM(estimated_revenue_eur) AS total_revenue_eur,
    ROUND(
      SAFE_DIVIDE(SUM(estimated_revenue_eur) * 1000, SUM(impressions)),
      2
    ) AS effective_cpm_eur
  FROM `portfolio.partner_ad_metrics`
  GROUP BY 1, 2
),
with_prev_day AS (
  SELECT
    *,
    LAG(total_impressions) OVER (PARTITION BY partner_id ORDER BY date) AS prev_impressions,
    LAG(total_revenue_eur) OVER (PARTITION BY partner_id ORDER BY date) AS prev_revenue_eur
  FROM daily_summary
)
SELECT
  date,
  partner_id,
  total_ad_requests,
  total_impressions,
  ROUND(
    SAFE_DIVIDE(total_impressions - prev_impressions, prev_impressions) * 100,
    2
  ) AS impressions_dod_pct,
  total_revenue_eur,
  ROUND(
    SAFE_DIVIDE(total_revenue_eur - prev_revenue_eur, prev_revenue_eur) * 100,
    2
  ) AS revenue_dod_pct,
  effective_cpm_eur
FROM with_prev_day
ORDER BY date, partner_id;


-- 2. Düşüşün hangi ülke ve cihaz kırılımında yoğunlaştığını bulma
WITH breakdown_daily AS (
  SELECT
    date,
    partner_id,
    country,
    device,
    SUM(ad_requests) AS ad_requests,
    SUM(impressions) AS impressions,
    ROUND(SAFE_DIVIDE(SUM(impressions), SUM(ad_requests)) * 100, 2) AS imp_per_req_pct,
    SUM(estimated_revenue_eur) AS revenue_eur
  FROM `portfolio.partner_ad_metrics`
  GROUP BY 1, 2, 3, 4
)
SELECT
  curr.date,
  curr.partner_id,
  curr.country,
  curr.device,
  prev.impressions AS prev_day_impressions,
  curr.impressions AS curr_day_impressions,
  ROUND(
    SAFE_DIVIDE(curr.impressions - prev.impressions, prev.impressions) * 100,
    2
  ) AS imp_change_pct,
  prev.imp_per_req_pct AS prev_imp_per_req_pct,
  curr.imp_per_req_pct AS curr_imp_per_req_pct,
  prev.revenue_eur AS prev_day_revenue_eur,
  curr.revenue_eur AS curr_day_revenue_eur
FROM breakdown_daily curr
LEFT JOIN breakdown_daily prev
  ON curr.partner_id = prev.partner_id
  AND curr.country = prev.country
  AND curr.device = prev.device
  AND curr.date = DATE_ADD(prev.date, INTERVAL 1 DAY)
WHERE curr.date = DATE '2026-11-24'
ORDER BY imp_change_pct ASC;
