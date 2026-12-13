-- ============================================================
-- 电商运营分析项目：核心指标与销售分析
-- 适用环境：MySQL / DataGrip
-- 成交口径：已付款、已发货、已完成；待付款、已取消不计入成交销售额。
-- ============================================================

-- 1. 核心指标汇总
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

-- 2. 每日销售趋势
SELECT
    DATE(order_time) AS order_date,
    COUNT(DISTINCT order_id) AS paid_order_cnt,
    COUNT(DISTINCT global_user_id) AS paid_user_cnt,
    ROUND(SUM(total_amount), 2) AS paid_sales_amount
FROM `order`
WHERE order_status IN ('已付款', '已发货', '已完成')
GROUP BY DATE(order_time)
ORDER BY order_date;

-- 3. 平台销售表现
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

-- 4. 品类销售表现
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

-- 5. 商品销售排行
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

-- 6. 支付方式分布
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY o.payment_method
ORDER BY paid_order_cnt DESC;

-- 7. 配送方式分布
SELECT
    o.shipping_method,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY o.shipping_method
ORDER BY paid_order_cnt DESC;
