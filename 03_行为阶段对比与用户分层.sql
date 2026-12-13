-- ============================================================
-- 电商运营分析项目：行为阶段对比与用户分层
-- 适用环境：MySQL / DataGrip
-- 口径说明：行为阶段为人群规模对比，不等同于严格逐级转化漏斗。
-- ============================================================

-- 1. 用户行为阶段对比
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

-- 2. 用户购买频次分层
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

-- 3. 会员等级表现
SELECT
    u.user_level,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    COUNT(DISTINCT o.global_user_id) AS paid_user_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.order_id), 2) AS avg_order_amount
FROM `order` o
INNER JOIN `user` u ON o.global_user_id = u.global_user_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY u.user_level
ORDER BY paid_sales_amount DESC;

-- 4. 城市销售表现
SELECT
    u.city,
    COUNT(DISTINCT o.order_id) AS paid_order_cnt,
    COUNT(DISTINCT o.global_user_id) AS paid_user_cnt,
    ROUND(SUM(o.total_amount), 2) AS paid_sales_amount
FROM `order` o
INNER JOIN `user` u ON o.global_user_id = u.global_user_id
WHERE o.order_status IN ('已付款', '已发货', '已完成')
GROUP BY u.city
ORDER BY paid_sales_amount DESC
LIMIT 20;
