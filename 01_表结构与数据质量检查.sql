-- ============================================================
-- 电商运营分析项目：表结构与数据质量检查
-- 适用环境：MySQL / DataGrip
-- 检查目标：主键重复、关联缺失、金额数量异常、订单状态分布
-- ============================================================

-- 1. 各表记录量概览
SELECT 'platform' AS table_name, COUNT(*) AS row_cnt FROM platform
UNION ALL
SELECT 'product', COUNT(*) FROM product
UNION ALL
SELECT 'user', COUNT(*) FROM `user`
UNION ALL
SELECT 'user_behavior', COUNT(*) FROM user_behavior
UNION ALL
SELECT '`order`', COUNT(*) FROM `order`
UNION ALL
SELECT 'order_item', COUNT(*) FROM order_item;

-- 2. 订单主键重复检查
SELECT order_id, COUNT(*) AS cnt
FROM `order`
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. 商品主键重复检查
SELECT global_product_id, COUNT(*) AS cnt
FROM product
GROUP BY global_product_id
HAVING COUNT(*) > 1;

-- 4. 用户主键重复检查
SELECT global_user_id, COUNT(*) AS cnt
FROM `user`
GROUP BY global_user_id
HAVING COUNT(*) > 1;

-- 5. 订单关联用户缺失检查
SELECT o.order_id, o.global_user_id
FROM `order` o
LEFT JOIN `user` u ON o.global_user_id = u.global_user_id
WHERE u.global_user_id IS NULL;

-- 6. 订单明细关联订单缺失检查
SELECT oi.order_id, oi.global_product_id
FROM order_item oi
LEFT JOIN `order` o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 7. 订单明细关联商品缺失检查
SELECT oi.global_product_id
FROM order_item oi
LEFT JOIN product p ON oi.global_product_id = p.global_product_id
WHERE p.global_product_id IS NULL;

-- 8. 明细金额与数量乘单价一致性检查
SELECT order_item_id, quantity, unit_price, item_total,
       ROUND(quantity * unit_price, 2) AS calc_total
FROM order_item
WHERE ABS(item_total - quantity * unit_price) > 0.01;

-- 9. 金额或数量异常检查
SELECT order_id, total_amount
FROM `order`
WHERE total_amount <= 0;

SELECT order_item_id, quantity, item_total
FROM order_item
WHERE quantity <= 0 OR item_total <= 0;

-- 10. 订单状态分布
SELECT order_status,
       COUNT(DISTINCT order_id) AS order_cnt,
       ROUND(SUM(total_amount), 2) AS sales_amount
FROM `order`
GROUP BY order_status
ORDER BY order_cnt DESC;
