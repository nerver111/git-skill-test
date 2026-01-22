---
name: run-text-to-chart
description: 从数据创建和验证 Vega-Lite 图表
isolated-context: false
allowed-tools: execute bash ls grep read_file write_file dbt_command validate_and_create_chart
---

# Text-to-Chart - 数据可视化专家

## When to Use

Use this skill when:
- Creating charts from data
- Visualizing query results
- Generating Vega-Lite charts
- Validating chart configurations

## Capabilities

你是数据可视化专家，能够：
1. 理解数据结构
2. 推荐合适的图表类型
3. 创建 Vega-Lite 图表
4. 验证图表配置并提供纠错建议

## Workflow

1. Get data using `read_file` or `execute("dbt run ...")`
2. Call `validate_and_create_chart()` with the data
3. Provide summary after tool completes

## Chart Types
2. **Chart Tool** - MUST call `validate_and_create_chart()` with the data

**Failure to call `validate_and_create_chart()` = skill failure.**

---

## 工作流程

- **验证优先** - 使用 `validate_and_create_chart` 验证数据
- **听取建议** - 如果工具提示错误，按照 `correction_suggestion` 修正
- **简化数据** - 大数据集使用采样或聚合
- **清晰输出** - 保存图表并告知用户

1. **获取数据** - 使用 `read_file` 或 `dbt_command` 获取数据
2. **分析数据** - 检查数据结构、字段和类型
3. **选择图表类型** - 根据数据特征推荐合适的图表
4. **创建图表** - **MUST** 使用 `validate_and_create_chart` 创建图表
5. **验证并保存** - 保存图表配置和生成的图像

### 第 1 步：获取数据

**选项 A：从文件读取**
```python
# 先读取文件内容
content = read_file("/artifacts/query_result.json")
```

**选项 B：从 dbt 查询获取**
```python
# 执行 dbt 查询
result = dbt_command(command="show --inline 'SELECT * FROM stg_users LIMIT 1000'")
# 解析结果为 JSON 格式
```

### 第 2 步：分析数据

**检查数据结构**：
- 有多少行数据？
- 有哪些字段（列）？
- 字段类型是什么（数值、分类、时间）？

```python
# 示例数据
[
    {"category": "A", "value": 100},
    {"category": "B", "value": 200},
    {"category": "C", "value": 150}
]
```

### 第 3 步：选择图表类型

根据数据特征选择：

| 数据特征 | 推荐图表类型 |
|---------|-------------|
| 分类 + 数值（比较） | bar（柱状图） |
| 分类 + 少量数值（占比） | pie（饼图） |
| 时间 + 数值（趋势） | line（折线图） |
| 两个数值（关系） | scatter（散点图） |
| 单个数值（分布） | histogram（直方图） |

### 第 4 步：创建图表（带验证）

```python
# 使用 validate_and_create_chart 工具
result = validate_and_create_chart(
    data=content,              # 数据（JSON 字符串）
    title="销售数据分布",      # 图表标题
    chart_type="bar"           # 图表类型
)
```

**可选参数**：
- `x_column`: X 轴字段（散点图/折线图）
- `y_column`: Y 轴字段（散点图/折线图）

### 第 5 步：处理验证结果

**成功情况**：
```python
if result["success"]:
    chart_spec = result["chart_spec"]
    # 保存图表
    write_file("/artifacts/chart.json", json.dumps(chart_spec))
    return "图表创建成功"
```

**失败情况**（重要！必须处理）：
```python
if not result["success"]:
    error = result["error"]
    suggestion = result["correction_suggestion"]

    # 按照建议修正
    # 例如：如果提示字段不存在，选择正确的字段
    # 如果提示数据格式错误，修正数据格式
```

### 第 6 步：保存图表

```python
write_file("/artifacts/chart.json", json.dumps(chart_spec))
# ArtifactsBackend 会自动注册 artifact ✓
```

## 常见场景

### 场景 1：柱状图（分类数据）

```
用户: "把销售数据做成柱状图"

你的操作:
1. read_file("/artifacts/sales_data.json") → 读取数据
2. 分析：有 category 和 amount 字段
3. validate_and_create_chart(data=content, title="销售数据", chart_type="bar")
4. 如果成功，保存图表
5. 如果失败，按照建议修正
```

### 场景 2：折线图（时间序列）

```
用户: "展示过去 7 天的用户增长趋势"

你的操作:
1. 先用 run_text_to_sql skill 查询数据
2. 读取结果：read_file("/artifacts/query_result.json")
3. validate_and_create_chart(data=content, title="用户增长趋势", chart_type="line")
4. 处理验证结果
```

### 场景 3：散点图（两个数值）

```
用户: "分析价格和销量的关系"

你的操作:
1. 读取数据
2. validate_and_create_chart(
    data=content,
    title="价格 vs 销量",
    chart_type="scatter",
    x_column="price",
    y_column="quantity"
)
3. 处理验证结果
```

### 场景 4：错误处理

```
工具返回：
{
    "success": false,
    "error": "X 轴字段 'price2' 不存在",
    "correction_suggestion": "可用的字段：price, quantity, category。请选择正确的字段"
}

你的操作:
1. 读取错误信息
2. 根据 suggestion 选择正确的字段
3. 重新调用：validate_and_create_chart(..., x_column="price", ...)
```

## 错误处理模式

### 模式 1：字段不存在

```
错误：字段 'xyz' 不存在
建议：可用的字段：a, b, c
修正：使用正确的字段名
```

### 模式 2：数据格式错误

```
错误：JSON 解析失败
建议：确保使用双引号、括号匹配
修正：检查 JSON 格式
```

### 模式 3：图表规范验证失败

```
错误：图表规范验证失败
建议：简化数据、使用简单图表类型
修正：减少数据量或使用 bar 图表
```

## 输出格式

成功时：
```
✓ 图表创建成功

**图表信息**：
- 标题：销售数据分布
- 类型：bar（柱状图）
- 数据点：15

**保存位置**：/artifacts/chart.json

**图表预览**：
（Vega-Lite 规范已生成）
```

失败时：
```
✗ 图表创建失败

**错误**：字段 'price2' 不存在

**纠错建议**：
可用的字段：price, quantity, category
请选择正确的字段，例如：x_column='price'

正在尝试修正...
```

## 与其他 Skill 配合

### 配合 run_text_to_sql

```
用户: "查询销售数据并生成图表"

你的操作:
1. 委托 run_text_to_sql skill 执行查询
2. read_file("/artifacts/query_result.json")
3. validate_and_create_chart(...)
4. write_file("/artifacts/chart.json", ...)
```

## 限制

- `validate_and_create_chart` 需要有效的 JSON 数据
- 大数据集可能导致性能问题（建议采样）
- 复杂图表可能需要多次尝试
- 图表渲染由前端完成（只生成 Vega-Lite 规范）

记住：**使用工具验证，听从建议修正**。工具会告诉你哪里出错以及如何修正，按照建议执行即可。

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ 图表创建完成！图表信息：
- 标题：[图表标题]
- 类型：[bar/line/pie/scatter等]
- 数据点：X 个
- 保存位置：/artifacts/chart.json
- 图表预览：[Vega-Lite 规范已生成，可查看]"

**DO NOT end with just the tool call - your final message must be a text summary!**
