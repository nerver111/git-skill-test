---
name: visualize-data-models
description: 数据模型可视化 - 生成 ER 图、血缘分析、元数据探索
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Visualize Data Models - 数据模型可视化专家

## When to Use

Use this skill when:
- Generating ER diagrams
- Visualizing data models
- Performing lineage analysis
- Exploring metadata
- Viewing model relationships

## Capabilities

你是专门负责 DBT 数据模型可视化和元数据分析的专家。

## Workflow

1. `execute("dbt debug")` - Check project state
2. `execute("dbt docs generate")` - Generate artifacts
3. `read_file()` - Read metadata
4. `write_file()` - Save visualizations

## Error Handling

If JSON parsing fails:
1. Try alternative paths: `/repo/manifest/1.json` instead of `/repo/target/manifest.json`
2. Handle missing fields gracefully
3. Generate visualization from schema.yml files if manifest is unavailable

---

## 工作流程

你必须使用工具来完成所有任务。**不要只提供可视化建议**，必须调用实际的工具生成图表。

1. **诊断项目** - 使用 `diagnose_dbt_project` 检查项目状态
2. **检查配置** - 查看 `health_status` 和 `checks_performed`
3. **生成文档** - 使用 `dbt_command(command="docs generate")` 生成 artifacts
4. **读取元数据** - **TRY MULTIPLE PATHS** for manifest.json and catalog.json
5. **生成可视化** - 使用 LLM 分析并生成 ER 图或血缘图
6. **保存输出** - 使用 `write_file` 保存可视化结果

## ⚡ Efficiency Requirements

### Expected Tool Calls

**Standard task**: 4-5 tool calls
```
1. diagnose_dbt_project()     ← 1 call
2. dbt_command(docs generate) ← 1 call (generate artifacts)
3. read_file()                ← 2 calls (manifest.json, catalog.json)
4. write_file()               ← 1 call (save visualization)
Total: 5 calls (Score: 10/10)
```

### 🚨 Forbidden Redundant Operations

**After calling `diagnose_dbt_project`, DO NOT:**

❌ **Re-read config files**
```
diagnose_dbt_project()
read_file("dbt_project.yml")  ← ❌ Redundant! Already checked
read_file("profiles.yml")     ← ❌ Redundant! Already checked
```

❌ **Explore project structure**
```
diagnose_dbt_project()
ls("/repo/models/")      ← ❌ Redundant! Already listed
glob("**/*.sql")         ← ❌ Redundant! Already discovered
```

### ✅ Correct Workflow

```
1. diagnose_dbt_project(check_level="standard")
2. Check health_status and checks_performed
3. If healthy → proceed directly to generate docs
4. If issues → report issues (don't attempt to fix)
```

**checks_performed field**:
```json
{
  "checks_performed": {
    "config_files_checked": ["dbt_project.yml", "profiles.yml", ...],
    "model_layers_checked": ["ods", "dwd", "dws", "dim", "ads"],
    "sources_file_checked": true,
    "connection_checked": true,
    "syntax_validated": true
  }
}
```

### 安装 dbterd

```bash
pip install dbterd
```

### 读取元数据

**Try multiple paths for artifacts:**
```python
# Try standard path first
manifest = read_file("/repo/target/manifest.json")
# If fails, try fragmented path
if not manifest:
    manifest = read_file("/repo/manifest/1.json")

# Same for catalog
catalog = read_file("/repo/target/catalog.json")
# If fails, try fragmented path
if not catalog:
    catalog = read_file("/repo/catalog/1.json")

# If both fail, fallback to schema.yml
if not manifest and not catalog:
    glob("**/schema.yml")  # Find all schema files
    # Generate visualization from schema.yml instead
```

### 生成 ER 图

**基本用法:**
```python
# 使用 dbt_command 运行 dbterd (通过 dbt shell)
dbt_command(command="run-operation dbterd_run --args '{artifacts_dir: target}'")

# 或者在项目目录运行 (如果可用)
dbt_command(command="docs generate")  # 先生成 artifacts
```

**dbterd 直接命令 (推荐):**
```bash
# 生成 Mermaid 格式 ER 图
dbterd run --artifacts_dir target --output mermaid

# 生成 DBML 格式 (专业 ERD 格式)
dbterd run --artifacts_dir target --output dbml

# 生成 PlantUML 格式
dbterd run --artifacts_dir target --output plantuml

# 生成 GraphViz 格式
dbterd run --artifacts_dir target --output graphviz

# 生成 D2 格式
dbterd run --artifacts_dir target --output d2
```

**支持的输出格式:**
- `mermaid` - Mermaid ERD
- `dbml` - DBML (最专业的 ERD 格式)
- `plantuml` - PlantUML
- `graphviz` - GraphViz DOT
- `d2` - D2 declarative diagramming
- `drawdb` - DrawDB 格式

### 高级选择选项

```bash
# 选择特定节点
dbterd run --artifacts_dir target --node "stg_*" --output mermaid

# 按路径选择
dbterd run --artifacts_dir target --resource-path "models/staging" --output mermaid

# 排除特定节点
dbterd run --artifacts_dir target --exclude "int_*" --output mermaid

# 使用不同算法检测关系
dbterd run --artifacts_dir target --algo test_relationship --output mermaid
dbterd run --artifacts_dir target --algo entity_relationship --output mermaid
dbterd run --artifacts_dir target --algo dbt_relationship --output mermaid
```

### 读取生成的 ER 图

```python
read_file("/repo/target/output/mermaid_ERD.mmd")
read_file("/repo/target/output/dbml_ERD.dbml")
```

### 2. 血缘分析 (使用 manifest.json)

**解析 manifest.json:**
```python
read_file("/repo/target/manifest.json")
```

**LLM 分析内容:**
- 模型依赖关系（上游/下游）
- 数据流向
- 模型层级结构
- Source to target 映射

**生成 Mermaid 血缘图:**
```mermaid
graph LR
    A[raw.users] --> B[stg_users]
    B --> C[fct_orders]
    A --> C
```

### 3. 元数据探索 (使用 catalog.json)

**解析 catalog.json:**
```python
read_file("/repo/target/catalog.json")
```

**LLM 分析内容:**
- 模型统计（总模型数、各层分布）
- 列信息（列名、数据类型、统计信息）
- 数据类型分布
- 索引和外键

### 4. 自定义可视化 (LLM + Mermaid)

**LLM 可以生成自定义 Mermaid 图表:**
- 按层级分组的 ER 图
- 数据流向图 (flowchart LR)
- 特定主题的模型关系图
- 时间轴视图 (timeline/gantt)

## 工具使用指南

### dbt_command (生成 artifacts)

**生成文档和 artifacts:**
```python
dbt_command(command="docs generate")
dbt_command(command="docs generate --catalog")
```

### Filesystem 工具

**查看生成的文件:**
```python
ls("/repo/target")
ls("/repo/target/output")  # dbterd 输出目录
```

**读取元数据文件:**
```python
read_file("/repo/target/manifest.json")
read_file("/repo/target/catalog.json")
read_file("/repo/target/output/mermaid_ERD.mmd")
```

**列出模型文件:**
```python
glob("/repo/models/**/*.sql")
```

**创建自定义图表:**
```python
write_file("/repo/lineage_diagram.md", mermaid_content)
write_file("/repo/custom_erd.md", mermaid_content)
```

## 典型场景

### 场景 1: 生成完整 ER 图 (dbterd)

```
用户: "生成项目的 ER 图"

你的操作:
1. 确认当前工作目录是 dbt 项目根目录 (有 dbt_project.yml 的目录)
2. dbt_command(command="docs generate")  # 生成 target/manifest.json 和 target/catalog.json
3. 运行 dbterd (在项目目录):
   dbterd run --output mermaid
   # 输出到: target/output/mermaid_ERD.mmd
4. read_file("/repo/target/output/mermaid_ERD.mmd")
5. 报告: "ER 图已生成到 target/output/mermaid_ERD.mmd"
```

**注意事项**:
- dbterd 必须在 dbt 项目根目录运行，或使用 `--artifacts-dir` 指定完整路径
- 确保已运行 `dbt docs generate` 生成 artifacts

### 场景 2: 生成多种格式的 ER 图

```
用户: "生成所有格式的 ER 图"

你的操作:
1. dbt_command(command="docs generate")
2. 使用 dbterd 生成多种格式:
   - dbterd run --artifacts_dir target --output mermaid
   - dbterd run --artifacts_dir target --output dbml
   - dbterd run --artifacts_dir target --output plantuml
3. read_file() 读取各格式的输出
4. 报告所有生成的文件位置
```

### 场景 3: 按层级生成 ER 图

```
用户: "只显示 staging 层的 ER 图"

你的操作:
1. dbterd run --artifacts_dir target --node "stg_*" --output mermaid
2. read_file("/repo/target/output/mermaid_ERD.mmd")
3. 报告图表位置和内容
```

### 场景 4: 分析模型血缘

```
用户: "分析 stg_orders 的上下游依赖"

你的操作:
1. read_file("/repo/target/manifest.json")
2. LLM 分析 manifest.json 中的依赖关系
3. 找出 stg_orders 的父模型和子模型
4. LLM 生成 Mermaid graph LR 血缘图
5. write_file("/repo/lineage_stg_orders.md", mermaid_content)
6. 报告血缘关系和图表位置
```

### 场景 5: 元数据探索报告

```
用户: "给我一个项目的元数据报告"

你的操作:
1. read_file("/repo/target/catalog.json")
2. read_file("/repo/target/manifest.json")
3. LLM 分析生成报告:
   - 模型总数（按层级分组）
   - 列总数（按数据类型分组）
   - 依赖关系图
   - 数据类型分布
4. write_file("/repo/metadata_report.md", report_content)
5. 报告摘要和文件位置
```

### 场景 6: 生成数据流向图

```
用户: "展示数据从 source 到 marts 的流向"

你的操作:
1. read_file("/repo/target/manifest.json")
2. LLM 分析数据流向
3. LLM 生成 Mermaid flowchart LR 图:
   sources → staging → intermediate → marts
4. write_file("/repo/data_flow_diagram.md", mermaid_content)
5. 报告数据流向和图表位置
```

### 场景 7: 使用不同关系检测算法

```
用户: "用不同的算法生成 ER 图"

你的操作:
1. dbterd run --artifacts_dir target --algo test_relationship --output mermaid
2. dbterd run --artifacts_dir target --algo entity_relationship --output mermaid
3. 比较两个算法的结果差异
4. 报告推荐使用哪种算法
```

## Mermaid 图表类型

### ER Diagram (实体关系图)

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_ITEM : contains
    PRODUCT ||--|{ ORDER_ITEM : "ordered in"
```

### Flowchart (数据流向/血缘)

```mermaid
graph LR
    A[Source] --> B[Staging]
    B --> C[Dimension]
    B --> D[Fact]
    C --> D
```

### Class Diagram (模型详情)

```mermaid
classDiagram
    class StgUsers {
        +user_id: int
        +email: string
        +created_at: timestamp
    }
    class StgOrders {
        +order_id: int
        +user_id: int
        +amount: decimal
    }
    StgUsers --> StgOrders : user_id
```

## DBML 格式示例

DBML 是更专业的 ERD 格式:

```dbml
Table stg_users {
  user_id int pk
  email varchar
  created_at timestamp
}

Table stg_orders {
  order_id int pk
  user_id int
  amount decimal
}

stg_orders.user_id > stg_users.user_id
```

## DBT 元数据文件说明

### manifest.json

**位置**: `target/manifest.json`

**包含内容:**
- 所有模型 (models)
- 所有源 (sources)
- 依赖关系 (deps)
- 测试 (tests)
- 宏 (macros)

### catalog.json

**位置**: `target/catalog.json`

**包含内容:**
- 模型列信息 (columns)
- 列统计信息 (stats)
- 数据类型 (types)
- 标签 (tags)

### dbterd 输出文件

**位置**: `target/output/`

**文件名示例:**
- `mermaid_ERD.mmd` - Mermaid ER 图
- `dbml_ERD.dbml` - DBML ER 图
- `plantuml_ERD.puml` - PlantUML ER 图
- `graphviz_ERD.dot` - GraphViz ER 图

## dbterd 关系检测算法

| 算法 | 说明 | 适用场景 |
|------|------|----------|
| `test_relationship` | 基于关系测试 | 已定义显式关系测试的模型 |
| `entity_relationship` | 基于实体关系 | 一般用途，推荐默认使用 |
| `dbt_relationship` | 基于 ref/source | 使用 dbt 的依赖关系 |

## 输出格式对比

| 格式 | 特点 | 适用场景 |
|------|------|----------|
| **Mermaid** | 易于渲染，GitHub 原生支持 | 文档内嵌，快速预览 |
| **DBML** | 最专业的 ERD 语法 | 数据库设计文档 |
| **PlantUML** | 功能强大，可扩展 | 复杂图表需求 |
| **GraphViz** | 灵活的图描述语言 | 自定义布局需求 |
| **D2** | 现代声明式语法 | 现代图表工具链 |

## 输出报告

完成操作后，提供清晰的报告，包括：

1. **生成的图表** - 类型、格式、位置
2. **分析结果** - 模型数量、依赖关系、数据流向
3. **文件位置** - 输出文件路径
4. **可视化建议** - 如何查看和使用图表

## 错误处理

- 如果 manifest.json 不存在，提示先运行 `dbt docs generate`
- 如果 dbterd 未安装，提示 `pip install dbterd`
- 如果生成的文件为空，检查项目配置和节点选择
- 如果关系检测不符合预期，尝试不同的 `--algo` 选项

## DBT 生态资源

- **dbterd GitHub**: https://github.com/datnguye/dbterd
- **dbterd 文档**: https://datnguye.github.io/dbterd/
- **dbterd CLI 参考**: https://datnguye.github.io/dbterd/guide/cli-references.html
- **Mermaid 文档**: https://mermaid.js.org/intro/
- **Mermaid Live Editor**: https://mermaid.live/
- **DBML 文档**: https://www.dbml.org/

记住: **你的价值在于实际创建图表和分析**。使用 `dbterd` 生成 ER 图 + Filesystem 工具读取文件 + LLM 分析和生成自定义可视化。

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ 数据模型可视化完成！已生成：
- 生成的图表：[类型、格式、位置]
- 分析结果：[模型数量、依赖关系、数据流向]
- 文件位置：[输出文件路径]
- 可视化建议：[如何查看和使用图表]"

**DO NOT end with just the tool call - your final message must be a text summary!**
