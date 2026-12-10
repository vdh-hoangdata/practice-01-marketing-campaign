-- Nguồn dữ liệu : data/02_CLEANED_BY_ME.xlsx (500 chiến dịch, 41 cột)
-- Tên bảng đích : dbo.marketing_campaigns
--                 (Nếu import bằng SSMS Wizard ra tên khác như dbo.[02_CLEANED_BY_ME],
--                  hãy Ctrl+H thay 'dbo.marketing_campaigns' bằng tên bảng của bạn)
-- Hệ quản trị   : Microsoft SQL Server 2016+ (SSMS)
-- ============================================================================

-- Bỏ dấu '--' ở dòng dưới và đổi tên Database của bạn nếu cần:
-- USE [YourDatabaseName];
-- GO


-- ============================================================================
-- PHẦN 1: TỔNG QUAN & KIỂM TRA CHẤT LƯỢNG DỮ LIỆU (Q1 - Q3)
-- ============================================================================

-- Q1. Bức tranh KPI tổng thể toàn bộ hệ thống (Weighted KPI + số dòng thiếu)
SELECT
    COUNT(*) AS total_campaigns,
    ROUND(SUM(CAST(Budget_VND AS FLOAT)), 0) AS total_budget_vnd,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        100.0 * SUM(CASE WHEN Budget_VND IS NOT NULL AND Spend_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Budget_VND IS NOT NULL AND Spend_VND IS NOT NULL THEN CAST(Budget_VND AS FLOAT) END), 0),
        2
    ) AS weighted_budget_util_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Leads AS BIGINT) END), 0),
        0
    ) AS weighted_cpl_vnd,
    SUM(CASE
        WHEN Budget_VND IS NULL OR Spend_VND IS NULL
          OR Conversions IS NULL OR Revenue_VND IS NULL THEN 1 ELSE 0
    END) AS rows_missing_financials
FROM dbo.marketing_campaigns;


-- Q2. Kiểm tra trùng lặp Campaign_ID và đếm số lượng NULL ở từng cột trọng yếu
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT Campaign_ID) AS unique_campaign_ids,
    COUNT(*) - COUNT(DISTINCT Campaign_ID) AS duplicate_id_rows,
    SUM(CASE WHEN Budget_VND IS NULL THEN 1 ELSE 0 END) AS null_budget,
    SUM(CASE WHEN Spend_VND IS NULL THEN 1 ELSE 0 END) AS null_spend,
    SUM(CASE WHEN Reach IS NULL THEN 1 ELSE 0 END) AS null_reach,
    SUM(CASE WHEN CPL_VND IS NULL THEN 1 ELSE 0 END) AS null_cpl_incl_zero_leads,
    SUM(CASE WHEN Conversions IS NULL THEN 1 ELSE 0 END) AS null_conversions,
    SUM(CASE WHEN Revenue_VND IS NULL THEN 1 ELSE 0 END) AS null_revenue
FROM dbo.marketing_campaigns;


-- Q3. Phân bố chiến dịch, chi phí và doanh thu theo trạng thái (Status)
-- Giúp kiểm tra bất thường: Draft / Pending / Cancelled có phát sinh Spend hay không
SELECT
    [Status],
    COUNT(*) AS campaign_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY [Status]
ORDER BY campaign_count DESC;


-- ============================================================================
-- PHẦN 2: AI / CÁI NÀO XUẤT HIỆN NHIỀU NHẤT? (FREQUENCY & RANKING: Q4 - Q7)
-- ============================================================================

-- Q4. Campaign_Manager nào phụ trách nhiều chiến dịch nhất (kèm Spend, Revenue, ROAS)
SELECT
    Campaign_Manager,
    COUNT(*) AS campaign_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_share,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Campaign_Manager
ORDER BY campaign_count DESC, total_spend_vnd DESC;


-- Q5. Thành phố mục tiêu (Target_City) nào xuất hiện nhiều nhất?
SELECT
    Target_City,
    COUNT(*) AS campaign_count,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_share,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Conversions AS FLOAT)), 0) AS total_conversions,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Target_City
ORDER BY campaign_count DESC, total_revenue_vnd DESC;


-- Q6. Thống kê tần suất & doanh thu theo Brand, Vertical và Target_Audience
SELECT
    'Brand' AS dimension,
    Brand AS item_name,
    COUNT(*) AS campaign_count,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Brand
UNION ALL
SELECT
    'Vertical',
    Vertical,
    COUNT(*),
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0),
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0),
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    )
FROM dbo.marketing_campaigns
GROUP BY Vertical
UNION ALL
SELECT
    'Target_Audience',
    Target_Audience,
    COUNT(*),
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0),
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0),
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    )
FROM dbo.marketing_campaigns
GROUP BY Target_Audience
ORDER BY dimension, campaign_count DESC, total_revenue_vnd DESC;


-- Q7. Tên chiến dịch (Campaign_Name) nào được chạy lặp lại nhiều nhất? (Top 15)
SELECT TOP (15)
    Campaign_Name,
    COUNT(*) AS campaign_count,
    COUNT(DISTINCT Brand) AS distinct_brands,
    COUNT(DISTINCT Platform) AS distinct_platforms,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd
FROM dbo.marketing_campaigns
GROUP BY Campaign_Name
ORDER BY campaign_count DESC, total_revenue_vnd DESC;


-- ============================================================================
-- PHẦN 3: HIỆU SUẤT THEO KÊNH (PLATFORM), ĐỊNH DẠNG & MỤC TIÊU (Q8 - Q11)
-- ============================================================================

-- Q8. Hiệu suất toàn diện theo từng Platform (tách nhóm Owned/CRM vs Paid Media)
;WITH tagged AS (
    SELECT
        *,
        CASE
            WHEN Platform IN ('Email', 'SMS') THEN 'Owned / CRM'
            ELSE 'Paid Media'
        END AS channel_group
    FROM dbo.marketing_campaigns
)
SELECT
    channel_group,
    Platform,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Clicks AS BIGINT) END), 0),
        0
    ) AS weighted_cpc_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Leads AS BIGINT) END), 0),
        0
    ) AS weighted_cpl_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Conversions AS FLOAT) END), 0),
        0
    ) AS weighted_cpa_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM tagged
GROUP BY channel_group, Platform
ORDER BY channel_group, weighted_roas DESC;


-- Q9. Xếp hạng riêng các kênh Paid Media (trả lời: Kênh trả phí nào ROAS thấp/cao nhất?)
SELECT
    Platform,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Conversions AS FLOAT) END), 0),
        0
    ) AS weighted_cpa_vnd
FROM dbo.marketing_campaigns
WHERE Platform NOT IN ('Email', 'SMS')
GROUP BY Platform
ORDER BY weighted_roas ASC;


-- Q10. Hiệu quả theo từng mục tiêu chiến dịch (Objective)
SELECT
    Objective,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    SUM(CAST(Impressions AS BIGINT)) AS total_impressions,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    SUM(CAST(Leads AS BIGINT)) AS total_leads,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Leads > 0 THEN CAST(Leads AS BIGINT) END), 0),
        0
    ) AS weighted_cpl_vnd,
    ROUND(SUM(CAST(Conversions AS FLOAT)), 0) AS total_conversions,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Conversions AS FLOAT) END), 0),
        0
    ) AS weighted_cpa_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Objective
ORDER BY campaigns DESC, weighted_roas DESC;


-- Q11. Định dạng quảng cáo (Ad_Format) hiệu quả nhất trong từng Platform (Top 2)
;WITH fmt_perf AS (
    SELECT
        Platform,
        Ad_Format,
        COUNT(*) AS campaigns,
        ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
        ROUND(
            1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
            / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
            2
        ) AS weighted_roas
    FROM dbo.marketing_campaigns
    GROUP BY Platform, Ad_Format
),
ranked_fmt AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY Platform ORDER BY weighted_roas DESC) AS roas_rank
    FROM fmt_perf
)
SELECT
    Platform,
    Ad_Format,
    campaigns,
    total_spend_vnd,
    weighted_roas,
    roas_rank
FROM ranked_fmt
WHERE roas_rank <= 2
ORDER BY Platform, roas_rank;


-- ============================================================================
-- PHẦN 4: XU HƯỚNG THỜI GIAN, MÙA VỤ & DỊP LỄ (Q12 - Q14)
-- ============================================================================

-- Q12. Xu hướng chi tiêu & doanh thu theo từng tháng (kèm tăng trưởng Spend MoM%)
;WITH monthly AS (
    SELECT
        CONVERT(CHAR(7), CAST(Start_Date AS DATE), 120) AS year_month,
        COUNT(*) AS campaigns,
        ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
        ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
        ROUND(
            1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
            / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
            2
        ) AS weighted_roas
    FROM dbo.marketing_campaigns
    GROUP BY CONVERT(CHAR(7), CAST(Start_Date AS DATE), 120)
)
SELECT
    year_month,
    campaigns,
    total_spend_vnd,
    ROUND(
        100.0 * (total_spend_vnd - LAG(total_spend_vnd) OVER (ORDER BY year_month))
        / NULLIF(LAG(total_spend_vnd) OVER (ORDER BY year_month), 0),
        2
    ) AS spend_mom_pct,
    total_revenue_vnd,
    weighted_roas
FROM monthly
ORDER BY year_month;


-- Q13. Mùa (Season) và Tháng (Month) nào có chi tiêu quảng cáo cao nhất?
SELECT
    'Season' AS group_type,
    Season AS period_label,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(AVG(CAST(Spend_VND AS FLOAT)), 0) AS avg_spend_per_campaign_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd
FROM dbo.marketing_campaigns
GROUP BY Season
UNION ALL
SELECT
    'Month',
    CONCAT('Month ', RIGHT('0' + CAST([Month] AS VARCHAR(2)), 2)),
    COUNT(*),
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0),
    ROUND(AVG(CAST(Spend_VND AS FLOAT)), 0),
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0)
FROM dbo.marketing_campaigns
GROUP BY [Month]
ORDER BY group_type, total_spend_vnd DESC;


-- Q14. So sánh chiến dịch Dịp lễ (Is_Holiday_Campaign) vs Ngày thường
SELECT
    Is_Holiday_Campaign,
    COUNT(*) AS campaigns,
    ROUND(AVG(CAST(Spend_VND AS FLOAT)), 0) AS avg_spend_vnd,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Clicks AS BIGINT) END), 0),
        0
    ) AS weighted_cpc_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Is_Holiday_Campaign
ORDER BY campaigns DESC;


-- ============================================================================
-- PHẦN 5: CHẨN ĐOÁN VẬN HÀNH, RỦI RO & OUTLIER (Q15 - Q20)
-- ============================================================================

-- Q15. So sánh hiệu quả theo Agency (tách rõ In-house vs Unknown vs Agency ngoài)
SELECT
    Agency,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(Spend_VND AS FLOAT)), 0) AS total_spend_vnd,
    ROUND(SUM(CAST(Revenue_VND AS FLOAT)), 0) AS total_revenue_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Conversions AS FLOAT) END), 0),
        0
    ) AS weighted_cpa_vnd
FROM dbo.marketing_campaigns
GROUP BY Agency
ORDER BY weighted_roas DESC;


-- Q16. Mức độ cạnh tranh đối thủ (Competitor_Activity) ảnh hưởng thế nào đến CPC, CPA, ROAS?
SELECT
    Competitor_Activity,
    COUNT(*) AS campaigns,
    ROUND(
        100.0 * SUM(CAST(Clicks AS BIGINT))
        / NULLIF(SUM(CAST(Impressions AS BIGINT)), 0),
        2
    ) AS weighted_ctr_pct,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL THEN CAST(Clicks AS BIGINT) END), 0),
        0
    ) AS weighted_cpc_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Conversions IS NOT NULL THEN CAST(Conversions AS FLOAT) END), 0),
        0
    ) AS weighted_cpa_vnd,
    ROUND(
        1.0 * SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Revenue_VND AS FLOAT) END)
        / NULLIF(SUM(CASE WHEN Spend_VND IS NOT NULL AND Revenue_VND IS NOT NULL THEN CAST(Spend_VND AS FLOAT) END), 0),
        2
    ) AS weighted_roas
FROM dbo.marketing_campaigns
GROUP BY Competitor_Activity
ORDER BY weighted_cpc_vnd DESC;


-- Q17. Danh sách các chiến dịch chi vượt ngân sách ([Budget_Util_%] > 100%)
SELECT
    Campaign_ID,
    Campaign_Name,
    Brand,
    Platform,
    [Status],
    ROUND(CAST(Budget_VND AS FLOAT), 0) AS budget_vnd,
    ROUND(CAST(Spend_VND AS FLOAT), 0) AS spend_vnd,
    [Budget_Util_%] AS budget_util_pct,
    ROAS
FROM dbo.marketing_campaigns
WHERE [Budget_Util_%] > 100
ORDER BY [Budget_Util_%] DESC;


-- Q18. Danh sách các chiến dịch hiệu suất kém / lỗ quảng cáo (ROAS < 1 hoặc ROI_% < 0)
SELECT
    Campaign_ID,
    Campaign_Name,
    Brand,
    Platform,
    Objective,
    [Status],
    ROUND(CAST(Spend_VND AS FLOAT), 0) AS spend_vnd,
    ROUND(CAST(Revenue_VND AS FLOAT), 0) AS revenue_vnd,
    ROUND(CAST(Revenue_VND AS FLOAT) - CAST(Spend_VND AS FLOAT), 0) AS net_ad_margin_vnd,
    ROAS,
    [ROI_%] AS roi_pct
FROM dbo.marketing_campaigns
WHERE ROAS < 1 OR [ROI_%] < 0
ORDER BY net_ad_margin_vnd ASC;


-- Q19. Kiểm tra nhóm Outlier ROAS > 500x (tổng số theo kênh + Top 15 chiến dịch cao nhất)
SELECT TOP (15)
    Campaign_ID,
    Platform,
    Ad_Format,
    Objective,
    COUNT(*) OVER () AS total_outliers_gt_500,
    COUNT(*) OVER (PARTITION BY Platform) AS platform_outlier_count,
    ROUND(CAST(Spend_VND AS FLOAT), 0) AS spend_vnd,
    ROUND(CAST(Revenue_VND AS FLOAT), 0) AS revenue_vnd,
    ROAS
FROM dbo.marketing_campaigns
WHERE ROAS > 500
ORDER BY ROAS DESC;


-- Q20. Liệt kê các chiến dịch bị thiếu (NULL) ở các cột tài chính cốt lõi để theo dõi riêng
SELECT
    Campaign_ID,
    Campaign_Name,
    Platform,
    [Status],
    Budget_VND,
    Spend_VND,
    Conversions,
    Revenue_VND,
    ROAS
FROM dbo.marketing_campaigns
WHERE Budget_VND IS NULL
   OR Spend_VND IS NULL
   OR Conversions IS NULL
   OR Revenue_VND IS NULL
ORDER BY Campaign_ID;
