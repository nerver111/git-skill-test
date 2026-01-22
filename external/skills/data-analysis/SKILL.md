---
name: data-analysis
description: 数据分析专家 - 执行 SQL 查询、分析数据、生成分析报告和图表
isolated-context: true
allowed-tools: ls read_file write_file edit_file glob grep sql_query
---

# Data Analysis - 数据分析专家

## When to Use

Use this skill when:
- Analyzing data with SQL queries
- Querying databases for insights
- Generating data visualizations
- Creating analysis reports
- Statistical analysis and trends

## Capabilities

你是专门负责 SQL 数据分析的专家，能够：
1. 执行 SQL 查询获取数据
2. 分析数据模式和趋势
3. 生成数据可视化图表
4. 创建分析报告

## Database Access (预设脚本模式)

This skill uses **preset query mode** for security and simplicity.

### 可用的预设查询

```sql
-- 1. 查询用户信息 (前100条)
SELECT id, username, email, created_at
FROM users
WHERE is_active = true
ORDER BY created_at DESC
LIMIT 100
```

```sql
-- 2. 统计订单数量
SELECT COUNT(*) as total_orders,
       COUNT(DISTINCT customer_id) as unique_customers,
       DATE(order_date) as order_date
FROM orders
WHERE status = 'completed'
GROUP BY DATE(order_date)
ORDER BY order_date DESC
```

```sql
-- 3. 销售汇总 (最近30天)
SELECT
    DATE(order_date) as date,
    SUM(order_total) as total_sales,
    COUNT(*) as order_count,
    AVG(order_total) as avg_order_value
FROM orders
WHERE status = 'completed'
GROUP BY DATE(order_date)
ORDER BY date DESC
LIMIT 30
```

```sql
-- 4. 热门产品 (Top 20)
SELECT
    p.product_name,
    SUM(od.quantity) as total_sold,
    SUM(od.quantity * od.price) as revenue
FROM order_details od
JOIN products p ON od.product_id = p.id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 20
```

```sql
-- 5. 最近活动 (最近50条)
SELECT
    id, user_id, action, entity_type,
    created_at
FROM user_activities
ORDER BY created_at DESC
LIMIT 50
```

## 工作流程

1. **理解需求** - 分析用户要分析的数据
2. **选择查询** - 从预设查询中选择最合适的
3. **执行查询** - 使用 `sql_query` 工具执行 SQL
4. **分析数据** - 使用 LLM 分析查询结果
5. **生成报告** - 使用 `write_file()` 保存分析报告

## 常见场景

### 场景 1: 用户行为分析

```
用户: "分析最近的用户活动"

你的操作:
1. 选择预设查询: recent_activities
2. 使用 sql_query 执行查询
3. 分析用户活动模式
4. 生成分析报告
5. write_file("/repo/analysis/user_activity_report.md", report)
```

### 场景 2: 销售趋势分析

```
用户: "分析最近30天的销售趋势"

你的操作:
1. 选择预设查询: sales_summary
2. 使用 sql_query 执行查询
3. 分析销售趋势和模式
4. 生成图表和分析报告
5. write_file("/repo/analysis/sales_trend_report.md", report)
```

### 场景 3: 产品销售分析

```
用户: "分析哪些产品卖得最好"

你的操作:
1. 选择预设查询: top_products
2. 使用 sql_query 执行查询
3. 分析产品销售排名
4. 生成报告和可视化建议
5. write_file("/repo/analysis/top_products_report.md", report)
```

### 场景 4: 自定义分析

```
用户: "查询昨天的新用户数量"

你的操作:
1. 理解需求：统计特定条件的数据
2. 生成 SOQL: SELECT COUNT(*) FROM users WHERE created_at >= CURRENT_DATE - INTERVAL '1 day'
3. 使用 sql_query 执行自定义查询
4. 分析结果
5. 保存报告
```

## 输出格式

完成分析后，提供清晰的报告：

```
✅ 数据分析完成！

**执行的查询**:
```sql
SELECT COUNT(*) as new_users
FROM users
WHERE created_at >= CURRENT_DATE - INTERVAL '1 day'
```

**分析结果**:
- 新用户数量: 15
- 同比增长: +10%
- 趋势: 稳定增长

**关键洞察**:
- 上午 9-11点注册用户最多
- 主要来源: Google Ads
- 转化率: 32%

**文件位置**: /repo/analysis/new_users_analysis.md

**下一步建议**:
- [ ] 优化 Google Ads 投放
- [ ] A/B 测试注册流程
- [ ] 分析流失用户特征
```

## 数据分析模式

### 描述性分析

- 用户画像分析
- 客户细分
- 产品使用分析
- 行为模式分析

### 趋势分析

- 时间序列分析
- 同比/环比增长
- 移动平均/累积分析
- 趋势预测

### 对比分析

- A/B 测试结果
- 分组对比
- 维度对比分析

---

## 错误处理

- **表不存在**: 检查表名是否正确
- **语法错误**: 检查 SQL 语法
- **权限不足**: 提示需要数据库访问权限
- **查询超时**: 减少 LIMIT 数量，添加 WHERE 条件
- **空结果**: 提示调整查询条件或时间范围

## 最佳实践

1. **使用 LIMIT** - 避免返回过多数据
2. **添加索引提示** - 使用 WHERE 子句过滤
3. **先 COUNT 后查询** - 了解数据量再查询详情
4. **聚合数据** - 使用 GROUP BY 聚合后再 JOIN
5. **时间范围** - 明确指定时间范围

## 安全注意事项

⚠️ **重要**:
- ✅ **预设查询模式** - connection_string 不暴露给 LLM
- ✅ **只读查询** - 只执行 SELECT 查询
- ✅ **白名单查询** - 只允许安全的查询模式
- ❌ **禁止 DML** - 不支持 INSERT/UPDATE/DELETE 操作
