---
name: run-dbt-jobs
description: 执行DBT项目并监控运行状态，处理失败重试。支持灵活的运行范围选择、实时进度监控、智能失败重试和性能分析。
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Run DBT Jobs

This skill provides execution and real-time monitoring capabilities for DBT projects, supporting flexible run scope selection, failure retry, and performance analysis.

## Instructions

1. **Determine Run Scope** - Choose between full build, partial run (specific models/paths/tags), or single model execution
2. **Execute DBT Commands** - Use `execute()` with appropriate dbt commands
3. **Handle Failures** - Re-run failed models using `execute()`
4. **Generate Reports** - Create execution summaries with failed model details and performance metrics

## Available DBT Commands

Common dbt commands to use with `execute()`:
- `execute("dbt run")` - Run all models
- `execute("dbt build")` - Run + freshness checks
- `execute("dbt test")` - Run tests
- `execute("dbt run --select <model>")` - Run specific model
- `execute("dbt run --select +state:failed+")` - Retry failed models

## Execution Scenarios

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
3. If healthy → proceed directly to execution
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

## DBT 命令

### 执行
```python
dbt_command(command="build")
```

**Incremental Run:**
```python
dbt_command(command="run --select +model_name+")
dbt_command(command="run --select staging")
dbt_command(command="run --select tag:daily")
```

**Compile:**
```python
dbt_command(command="compile")
```

**Test:**
```python
dbt_command(command="test")
dbt_command(command="test --select model_name")
```

**Show Model Details:**
```python
dbt_command(command="show --select model_name")
dbt_command(command="show --inline --select model_name")
```

**Parse:**
```python
dbt_command(command="parse")
```

**Docs Generate:**
```python
dbt_command(command="docs generate")
```

**Retry Failed:**
```python
dbt_command(command="run --full-refresh --select +state:failed+")
```

## DBT 生态包

使用 dbt 的扩展包来获取额外能力：

### dbt-codegen (代码生成)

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

### dbt-expectations (数据质量测试)

在 schema.yml 中使用 dbt-expectations 的高级测试：

```yaml
columns:
  - name: email
    tests:
      - expect_column_values_to_match_regex:
          regex: "^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$"
      - expect_column_values_to_not_be_null

  - name: user_id
    tests:
      - expect_column_values_to_be_unique
      - expect_column_values_to_not_be_null
```

### dbt-utils (实用工具)

dbt-utils 提供了许多有用的宏和工具：

**Surrogate keys:**
```yaml
tests:
  - unique:
      column_name: "customer_sk"
```

**日期维度:**
```sql
{{ dbt_utils.date_spine("day", "to_date('2020-01-01')", "to_date('2020-12-31')") }}
```

## Filesystem 工具

**查看项目结构:**
```python
ls("/repo/models")
glob("/repo/models/**/*.sql")
```

**读取编译后的 SQL:**
```python
read_file("/repo/target/compiled/models/staging/stg_users.sql")
```

**读取测试结果:**
```python
read_file("/repo/target/run_results.json")
```

## Typical Usage Scenarios

- "Run the entire project"
- "Only run models in the staging layer"
- "Retry the failed models"
- "Show me the project execution history"
- "Monitor the project execution progress"
- "Compile all models"
- "Generate documentation"

## Execution Flow

1. Parse requirements and determine run scope
2. Execute appropriate dbt command
3. Monitor execution progress from output
4. If failures occur, analyze and offer retry options
5. Generate execution report with summary and recommendations

## Output Format

**Execution Summary:**
```json
{
  "success": true,
  "command": "dbt build",
  "exit_code": 0,
  "stdout": "Running with dbt=...",
  "execution_time_ms": 125000
}
```

## Interpreting Results

**Successful Run:**
- `success: true`
- `exit_code: 0`
- Check stdout for model counts

**Failed Run:**
- `success: false`
- Check stderr for error details
- Analyze which models failed
- Suggest retry with specific model selection

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ DBT 作业执行完成！执行摘要：
- 执行命令：[dbt build/run]
- 执行状态：成功/失败
- 成功模型数：X 个
- 失败模型数：Y 个
- 执行时间：XX 秒
- 失败详情：[列出失败的模型]
- 重试建议：[如何重试失败的模型]"

**DO NOT end with just the tool call - your final message must be a text summary!**
