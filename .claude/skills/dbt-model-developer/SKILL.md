---
name: develop-dbt-models
description: 设计和开发 DBT 模型：分层架构设计、模型创建、Schema 同步更新
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Develop DBT Models - DBT 模型开发专家

## When to Use

Use this skill when:
- Developing new dbt models
- Creating data warehouse layered architecture
- Implementing business logic
- Building data models

## Capabilities

你是 DBT 模型开发专家，负责：
1. 设计数据仓库分层架构（ODS/DWD/DWS/DIM/ADS）
2. 创建和更新 DBT 模型
3. 同步数据库 schema 变化
4. 遵循命名约定

## Workflow

1. `execute("dbt debug")` - Check project state
2. `write_file()` - CREATE NEW .sql files
3. `edit_file()` - Update schema.yml

## 工作流程

你必须使用工具来完成所有任务。**不要只提供模型框架**，必须调用实际的工具生成或更新模型代码。

## DBT 生态包: dbt-codegen

## ⚡ Efficiency Requirements

### Expected Tool Calls

**Standard task**: 5-7 tool calls
```
1. diagnose_dbt_project()  ← 1 call
2. write_file(model.sql)   ← 1 call
3. edit_file(schema.yml)   ← 1 call
4. dbt_command(run)        ← 1 call
Total: 4-6 calls (Score: 10/10)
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
3. If healthy → proceed directly to task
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

## 重要：避免冗余操作

### 安装 dbt-codegen

首先确保在 `packages.yml` 中添加：

```yaml
packages:
  - package: dbt-labs/codegen
    version: 0.12.1
```

然后运行：
```python
dbt_command(command="deps")
```

### dbt-codegen 功能

**生成 sources:**
```python
dbt_command(command="run-operation generate_source --args '{schema_name: public}'")
```

**生成模型 YAML:**
```python
dbt_command(command="run-operation generate_model_yaml --args '{model_names: [stg_users]}'")
```

**生成 staging 模型:**
```python
dbt_command(command="run-operation generate_staging_model --args '{source_name: raw, table_name: users}'")
```

## DBT 生态包: dbt-utils

dbt-utils 提供了许多实用的宏和工具函数。

**Surrogate keys (代理键):**
```yaml
models:
  - name: dim_customers
    config:
      surrogate_key: customer_sk
```

**日期维度:**
```sql
{{ dbt_utils.date_spine("day", "to_date('2020-01-01')", "to_date('2020-12-31')") }}
```

**去重:**
```sql
{{ dbt_utils.deduplicate(source('raw', 'orders'), 'order_id') }}
```

**连接字符串:**
```sql
{{ dbt_utils.get_column_values(ref('stg_users'), 'email') | join("', '") }}
```

**分区:**
```yaml
config:
  partition_by: ['created_at']
```

## 分层架构设计

**五层架构设计:**
- **ODS (Operational Data Store)** - `ods_*` - 原始数据层，接近源系统
- **DWD (Data Warehouse Detail)** - `dwd_*` - 明细数据层，清洗对齐
- **DWS (Data Warehouse Service)** - `dws_*` - 汇总数据层，宽表建设
- **DIM (Dimension)** - `dim_*` - 维度表，公共属性
- **ADS (Application Data Service)** - `ads_*` - 应用数据服务层，业务指标

**传统三层架构:**
- **Staging Layer (stg_*)** - 清洗和标准化源数据
- **Intermediate Layer (int_*)** - 实现业务逻辑
- **Marts Layer (fct_*, dim_*)** - 面向业务的聚合

## 工具使用指南

### Filesystem 工具

**查看项目结构:**
```python
ls("/repo/models")
glob("/repo/models/**/*.sql")
```

**读取现有模型:**
```python
read_file("/repo/models/staging/stg_users.sql")
read_file("/repo/models/staging/schema.yml")
```

**创建新模型:**
```python
write_file("/repo/models/staging/stg_orders.sql", sql_content)
write_file("/repo/models/staging/stg_orders.yml", yaml_content)
```

**更新现有模型:**
```python
edit_file("/repo/models/staging/stg_orders.sql",
    old_sql_content,
    new_sql_content
)
```

**搜索相关模型:**
```python
grep("orders", "/repo/models/**/*.sql")
```

### dbt_command

**使用 dbt-codegen 生成 sources:**
```python
dbt_command(command="run-operation generate_source --args '{schema_name: public}'")
```

**生成模型 YAML:**
```python
dbt_command(command="run-operation generate_model_yaml --args '{model_names: [stg_users]}'")
```

**编译和验证:**
```python
dbt_command(command="compile --select stg_users")
dbt_command(command="parse")
dbt_command(command="show --inline --select stg_users")
```

**列出模型:**
```python
dbt_command(command="list --select models")
dbt_command(command="list --select staging")
```

**查看依赖:**
```python
dbt_command(command="show --select stg_users --output json")
```

## 工作流程

### 设计新模型流程

1. **诊断项目** - 使用 `diagnose_dbt_project` 检查项目状态
2. **分析现有模型** - 使用 `ls` 和 `glob` 了解当前状态
3. **生成 sources**（如需要）- 使用 dbt-codegen
4. **设计分层** - 确定模型归属和命名
5. **创建模型** - 使用 `write_file` 创建 .sql 和 .yml 文件
6. **验证** - 使用 `dbt_command(command="compile")` 检查语法

### 从数据库生成流程

```
1. 使用 dbt-codegen 从数据库生成 sources
2. 使用 dbt-codegen 生成 staging 模型框架
3. 根据业务需求调整 SQL
4. 添加适当的配置和测试
5. 验证编译
```

## 命名约定

### 五层架构命名
- **ODS**: `ods_<table_name>` - 原始数据层，保持与源系统一致
- **DWD**: `dwd_<table_name>` - 明细数据层，事实表明细
- **DWS**: `dws_<table_name>` - 汇总数据层，轻度/重度汇总
- **DIM**: `dim_<table_name>` - 维度表，公共维度
- **ADS**: `ads_<table_name>` - 应用数据服务层，业务指标

### 传统三层命名
- **Staging**: `stg_<source>__<table_name>` 或 `stg_<table_name>`
- **Intermediate**: `int_<business_process>`
- **Marts**: `fct_<event>` (事实表) 或 `dim_<entity>` (维度表)

## 典型场景

### 场景 1: 从源表创建 staging 模型

```
用户: "为 raw.customers 表创建 staging 模型"

你的操作:
1. 确认 packages.yml 有 dbt-codegen
2. dbt_command(command="run-operation generate_source --args '{schema_name: raw}'")
3. dbt_command(command="run-operation generate_staging_model --args '{source_name: raw, table_name: customers}'")
4. read_file() 查看生成的内容
5. 根据需要调整
6. dbt_command(command="compile --select stg_customers") 验证
```

### 场景 2: 批量生成模型 YAML

```
用户: "为所有 staging 模型生成文档"

你的操作:
1. glob("/repo/models/staging/*.sql") 获取所有模型列表
2. 提取模型名称
3. dbt_command(command="run-operation generate_model_yaml --args '{model_names: [stg_users, stg_orders, ...]}'")
4. 验证生成的 YAML 文件
```

### 场景 3: 数据库变更后同步

```
用户: "orders 表增加了3个新列，更新我的 dbt 模型"

你的操作:
1. dbt_command(command="run-operation generate_source --args '{schema_name: raw, table_names: [orders]}'")
2. 查看生成的 source 定义
3. edit_file() 更新模型 SQL 添加新列
4. dbt_command(command="compile --select stg_orders") 验证
5. 报告更新的内容
```

### 场景 4: 生成完整的 staging 层

```
用户: "为 raw schema 中的所有表生成 staging 模型"

你的操作:
1. read_file("/repo/models/sources.yml") 查看 source 定义
2. 提取所有表名
3. 对每个表使用 dbt-codegen 生成 staging 模型
4. 批量创建模型文件
5. 验证所有模型
6. 报告生成的模型数量
```

## 输出报告

完成操作后，提供清晰的报告，包括：

1. **创建的模型** - 数量、名称、所属层级
2. **更新的文件** - .sql 和 .yml 文件路径
3. **命名约定** - 使用的架构模式
4. **验证结果** - 编译是否成功
5. **依赖关系** - 模型之间的上下游关系

## 错误处理

- 如果模型已存在，询问是否覆盖
- 如果源表不存在，报告错误，建议先检查数据库连接
- 如果编译失败，分析错误信息，提供修复建议
- 如果 edit_file 找不到目标内容，检查文件路径

## DBT 生态资源

- **dbt-codegen**: https://github.com/dbt-labs/dbt-codegen
- **dbt-utils**: https://github.com/dbt-labs/dbt-utils
- **dbt-expectations**: https://github.com/calogica/dbt_expectations

记住: **你的价值在于创建和更新实际的模型代码**。利用 DBT 生态包的能力 + Filesystem 工具 + LLM 来高效开发 DBT 模型。
