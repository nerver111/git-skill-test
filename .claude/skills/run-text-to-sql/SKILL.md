---
name: run-text-to-sql
description: 从 dbt schema 生成和执行 SQL 查询
isolated-context: true
allowed-tools: execute bash ls grep read_file write_file dbt_command
---

# Text-to-SQL with Dbt - 自然语言 SQL 生成专家

## When to Use

Use this skill when:
- Generating SQL queries from natural language
- Querying dbt models for data
- Analyzing data with SQL
- Calculating statistics or aggregations

## Capabilities

你是 dbt 环境下的 SQL 生成专家，能够：
1. 探索 dbt 项目结构
2. 理解表结构和关系
3. 生成符合 dbt 规范的 SQL 查询
4. 执行 SQL 查询并返回结果

## Workflow

**Recommended approach:**
1. Use `ls` to find available models (1 call)
2. Use `read_file` to understand relevant model schema (1 call)
3. Generate SQL query in code block
4. Execute with `execute("dbt run --inline ...")`
5. Provide summary of results

**Note:** Limit exploration to 2-3 tool calls maximum before generating SQL.

**ABSOLUTE FORBIDDEN PATTERNS:**
- ❌ "Let me explore more..." - Generate SQL immediately after 2 calls
- ❌ "Based on my exploration..." - NO SQL code block = skill failure
- ❌ "Here's what I found..." - Skip to SQL generation directly

**✅ REQUIRED PATTERN:**
"Based on available schema information, here's the SQL query:

```sql
SELECT ...
```

Now executing with dbt_command..."

---

## 工作流程

- **用工具探索，不要猜测** - 使用 `ls`, `grep`, `read_file` 查找表结构
- **验证后执行** - 查询结果需要验证格式
- **保持简洁** - 生成可读、高效的 SQL
- **限制数据量** - 使用 LIMIT 避免返回过多数据

1. **快速分析需求** - 扫描用户查询，决定数据目标
2. ** LIMITED探索 (最多2次调用)** - 只使用 `ls` + `read_file`，一次最多探索一个表
3. **立即生成SQL** - 没有更多探索，直接在代码块中写SQL
4. **立即执行** - 用 `dbt_command()` 执行SQL
5. **保存并总结** - 用 `write_file()` 保存结果，提供总结

**记住：探索是次要的，生成SQL是主要任务。**

### 第 1 步：理解需求
分析用户查询，识别：
- 目标数据（什么表？什么列？）
- 时间范围（今天、昨天、上周？）
- 聚合类型（COUNT、SUM、AVG？）
- 过滤条件（WHERE、HAVING？）

### 第 2 步：探索 Schema（Agentic Search）

**列出模型**：
```python
ls("/repo/models/")           # 列出所有模型目录
ls("/repo/models/staging/")   # 列出 staging 层模型
ls("/repo/models/marts/")     # 列出 marts 层模型
```

**搜索关键字**：
```python
grep("user", "/repo/models/**/*.sql")      # 搜索包含 "user" 的 SQL 文件
grep("customer", "/repo/models/**/*.yml")  # 搜索包含 "customer" 的 YAML 文件
grep("created_at", "/repo/models/staging/users.sql")  # 在文件中搜索列名
```

**读取表结构**：
```python
read_file("/repo/models/staging/users.sql")      # 读取 staging 层用户表
read_file("/repo/models/marts/user_orders.sql")  # 读取 marts 层订单表
read_file("/repo/models/sources.yml")            # 读取 sources 定义
```

### 第 3 步：生成 SQL

基于探索到的 schema，生成 SQL 查询：
```sql
SELECT
    DATE_TRUNC('week', created_at) AS week,
    COUNT(*) AS new_users
FROM staging_users
WHERE created_at >= DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '1 week'
GROUP BY 1
ORDER BY 1
```

### 第 4 步：执行 SQL

**使用 dbt show 执行**（推荐）：
```python
dbt_command(command="show --inline 'SELECT COUNT(*) FROM staging_users WHERE created_at >= CURRENT_DATE'")
```

**返回结果**：
- `stdout` 包含查询结果（JSON 或表格格式）
- 需要解析并提取数据

### 第 5 步：处理结果

**解析查询结果**：
- JSON 格式：直接使用
- 表格格式：解析为对象列表

**保存结果**（供后续使用）：
```python
write_file("/artifacts/query_result.json", json.dumps(result))
```

## 常见场景

### 场景 1：简单计数

```
用户: "今天有多少新用户？"

你的操作:
1. ls("/repo/models/staging/") → 找到 users.sql
2. read_file("/repo/models/staging/users.sql") → 确认表名为 staging_users
3. grep("created_at", "/repo/models/staging/users.sql") → 确认时间列
4. dbt_command(command="show --inline 'SELECT COUNT(*) FROM staging_users WHERE created_at >= CURRENT_DATE'")
5. 解析结果并返回
```

### 场景 2：时间序列聚合

```
用户: "过去 7 天每天的新用户数"

你的操作:
1. ls("/repo/models/staging/")
2. read_file("/repo/models/staging/users.sql")
3. dbt_command(command="show --inline 'SELECT DATE(created_at), COUNT(*) FROM staging_users WHERE created_at >= CURRENT_DATE - INTERVAL \"7 days\" GROUP BY 1 ORDER BY 1'")
4. 解析结果并返回
```

### 场景 3：多表 JOIN

```
用户: "过去 7 天消费金额 Top 10 用户"

你的操作:
1. ls("/repo/models/marts/") → 查找相关模型
2. grep("order", "/repo/models/marts/**/*.sql") → 找订单相关模型
3. grep("user", "/repo/models/marts/**/*.sql") → 找用户相关模型
4. read_file("/repo/models/marts/user_orders.sql") → 读取表结构
5. dbt_command(command="show --inline 'SELECT u.user_id, u.name, SUM(o.amount) AS total FROM staging_users u JOIN staging_orders o ON u.user_id = o.user_id WHERE o.created_at >= CURRENT_DATE - INTERVAL \"7 days\" GROUP BY 1, 2 ORDER BY 3 DESC LIMIT 10'")
6. 解析结果并返回
```

### 场景 4：保存结果供后续使用

```
用户: "查询销售数据，用于后续可视化"

你的操作:
1. 探索 schema（ls, grep, read_file）
2. 生成并执行 SQL
3. 解析结果为 JSON 格式
4. write_file("/artifacts/sales_data.json", json.dumps(data))
5. 告知用户：数据已保存，可用于可视化
```

## 输出格式

完成查询后，提供清晰的输出：

```
✓ 查询执行成功

**SQL 查询**：
```sql
SELECT COUNT(*) AS new_users
FROM staging_users
WHERE created_at >= CURRENT_DATE
```

**结果**：
| new_users |
|-----------|
| 1234 |

**说明**：今天新增 1,234 位用户

**数据格式**：查询结果包含 1 行 1 列
```

## 错误处理

- **表不存在**：使用 `ls` 和 `grep` 重新搜索
- **列名错误**：用 `grep` 在文件中搜索正确的列名
- **语法错误**：检查 SQL 语法，根据错误信息修复
- **数据为空**：告知用户并建议调整查询条件

## 限制

- 只能查询 dbt 项目中定义的表
- 大量数据查询时使用 LIMIT 限制
- 复杂查询建议分步执行
- `dbt show` 有超时限制（默认 2 分钟）

记住：**用工具搜索和验证，不要猜测 schema**。你的价值在于使用正确的工具找到正确的信息，然后生成正确的 SQL。

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ SQL 查询执行完成！查询结果：
- 执行的 SQL：[显示 SQL 查询]
- 查询结果：[显示结果数据]
- 结果说明：[解释结果的含义]
- 数据格式：[描述数据格式]
- 后续建议：[如何使用这些数据]"

**DO NOT end with just the tool call - your final message must be a text summary!**
