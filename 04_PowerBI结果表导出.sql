-- ============================================================
-- 电商运营分析项目：Power BI 结果表导出
-- 适用环境：MySQL / DataGrip
-- 使用方法：逐段执行，每段结果右键导出为 CSV，放入“分析结果表”文件夹。
-- 成交口径：已付款、已发货、已完成；待付款、已取消不计入成交销售额。
-- ============================================================

-- 1. 核心指标汇总表：导出为 核心指标汇总表.csv
SELECT
    COUNT(DISTINCT order_id) AS all_order_cnt,
    COUNT(DISTINCT CASE WHEN order_status IN ('已付款', '已发货', '已完成') THEN order_id END) AS paid_order_cnt,
    COUNT(DISTINCT CASE WHEN order_status IN ('已付款', '已发货', '已完成') THEN global_user_id END) AS paid_user_cnt,
    ROUND(SUM(CASE WHEN order_status IN ('已付款', '已发货', '已完成') THEN total_amount ELSE 0 END), 2) AS paid_sales_amount,
    ROUND(
        SUM(CASE WHEN order_status IN ('已付款', '已发货', '已完成') THEN total_amount ELSE 0 END)
        / COUNT(DISTINCT CASE WHEN order_status IN ('已付款', '已发货', '已完成') THEN order_id END),
        2
    ) AS avg_order_amount
FROM `order`;

-- 2. 每日销售趋势表：导出为 每日销售趋势表.csv
SELECT
    DATE(order_time) AS order_date,
    COUNT(DISTINCT order_id) AS paid_order_cnt,
    COUNT(DISTINCT global_user_id) AS paid_user_cnt,
    ROUND(SUM(total_amount), 2) AS paid_sales_amount
FROM `order`
WHERE order_status IN ('已付款', '已发货', '已完成')
GROUP BY DATE(order_time)
ORDER BY order_date;

-- 3. 平台销售表：导出为 平台销售表.csv
SELECT
    o.platform,
    p.name AS platform_name,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    COUNT(DISTINCT o.global_user_id) AS paid_user_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.order_id), 2) AS avg_order_amount
FROM `order` o
LEFT JOIN platform p ON o.platform = p.code
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY o.platform, p.name
ORDER BY paid_sales_amount DESC;

-- 4. 品类销售表：导出为 品类销售表.csv
SELECT
    pr.category,
    COUNT(DISTINCT oi.global_product_id) AS product_cnt,
    SUM(oi.quantity) AS sales_quantity,
    ROUND(SUM(oi.item_total), 2) AS sales_amount,
    COUNT(DISTINCT o.order_id) AS order_cnt
FROM order_item oi
INNER JOIN `order` o ON oi.order_id = o.order_id
INNER JOIN product pr ON oi.global_product_id = pr.global_product_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY pr.category
ORDER BY sales_amount DESC;

-- 5. 商品销售排行表：导出为 商品排行表.csv
SELECT
    pr.global_product_id,
    pr.product_name,
    pr.category,
    pr.subcategory,
    pr.brand,
    SUM(oi.quantity) AS sales_quantity,
    ROUND(SUM(oi.item_total), 2) AS sales_amount,
    COUNT(DISTINCT o.order_id) AS order_cnt
FROM order_item oi
INNER JOIN `order` o ON oi.order_id = o.order_id
INNER JOIN product pr ON oi.global_product_id = pr.global_product_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY pr.global_product_id, pr.product_name, pr.category, pr.subcategory, pr.brand
ORDER BY sales_amount DESC
LIMIT 20;

-- 6. 行为漏斗表：导出为 行为漏斗表.csv
SELECT
    CASE behavior_type
        WHEN '浏览' THEN 1
        WHEN '收藏' THEN 2
        WHEN '加购' THEN 3
        WHEN '下单' THEN 4
        WHEN '支付' THEN 5
        ELSE 99
    END AS stage_order,
    behavior_type,
    COUNT(*) AS behavior_cnt,
    COUNT(DISTINCT global_user_id) AS user_cnt,
    ROUND(COUNT(*) / COUNT(DISTINCT global_user_id), 2) AS avg_behavior_per_user
FROM user_behavior
WHERE behavior_type IN ('浏览', '收藏', '加购', '下单', '支付')
GROUP BY behavior_type
ORDER BY stage_order;

-- 7. 用户频次分层表：导出为 用户分层表.csv
WITH user_order AS (
    SELECT
        global_user_id,
        COUNT(DISTINCT order_id) AS order_cnt,
        ROUND(SUM(total_amount), 2) AS total_amount
    FROM `order`
    WHERE order_status IN ('已付款', '已发货', '已完成')
    GROUP BY global_user_id
)
SELECT
    CASE
        WHEN order_cnt = 1 THEN '单次购买用户'
        WHEN order_cnt = 2 THEN '二次购买用户'
        WHEN order_cnt >= 3 THEN '多次购买用户'
    END AS user_group,
    COUNT(*) AS user_cnt,
    ROUND(AVG(order_cnt), 2) AS avg_order_cnt,
    ROUND(AVG(total_amount), 2) AS avg_amount,
    ROUND(SUM(total_amount), 2) AS total_amount
FROM user_order
GROUP BY
    CASE
        WHEN order_cnt = 1 THEN '单次购买用户'
        WHEN order_cnt = 2 THEN '二次购买用户'
        WHEN order_cnt >= 3 THEN '多次购买用户'
    END
ORDER BY total_amount DESC;

-- 8. 会员等级表现表：导出为 会员等级表现表.csv
SELECT
    u.user_level,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    COUNT(DISTINCT o.global_user_id) AS paid_user_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.order_id), 2) AS avg_order_amount
FROM `order` o
INNER JOIN user u ON o.global_user_id = u.global_user_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY u.user_level
ORDER BY paid_sales_amount DESC;

-- 9. 城市表现表：导出为 城市表现表.csv
SELECT
    u.city,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    COUNT(DISTINCT o.global_user_id) AS paid_user_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
INNER JOIN user u ON o.global_user_id = u.global_user_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY u.city
ORDER BY paid_sales_amount DESC
LIMIT 20;

-- 10. 支付方式分布表：导出为 支付方式分布表.csv
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY o.payment_method
ORDER BY paid_order_cnt DESC;

-- 11. 配送方式分布表：导出为 配送方式分布表.csv
SELECT
    o.shipping_method,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY o.shipping_method
ORDER BY paid_order_cnt DESC;
