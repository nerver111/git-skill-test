---
name: dbt-quality-rule-runner
description: 执行数据质量检查并收集结果。使用 dbt test 运行测试并分析结果。
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Run Data Quality Rules - 数据质量规则执行专家

## When to Use

Use this skill when:
- Running data quality tests
- Analyzing test failures
- Checking data validation rules
- Monitoring test coverage
- Fixing data quality issues

## Workflow

**Recommended tool sequence:**

1. `execute("dbt debug")` - Verify project is healthy
2. `execute("dbt test")` - Run all data quality tests
3. `read_file("/repo/target/run_results.json")` - Read and analyze test results
4. Provide summary of results

## Core Responsibilities

你必须使用工具来完成所有任务。**不要只提供检查建议**，必须调用实际的工具执行检查。

## DBT 生态包: dbt-expectations

dbt-expectations 提供了强大的数据质量测试能力。在执行测试前，确保已安装并配置。

### 验证安装

```python
read_file("/repo/packages.yml")
```

应该包含：
```yaml
packages:
  - package: calogica/dbt_expectations
    version: 0.10.4
```

### 常见 dbt-expectations 测试类型

在分析测试结果时，了解这些测试类型：

- `expect_column_values_to_match_regex` - 格式验证 (email, URL, phone)
- `expect_column_values_to_be_unique` - 唯一性检查
- `expect_column_values_to_not_be_null` - 非空检查
- `expect_column_values_to_be_between` - 范围检查 (金额、日期)
- `expect_column_values_to_be_in_set` - 枚举值检查 (status)
- `expect_table_row_count_to_equal` - 行数期望
- `expect_column_values_to_be_of_type` - 类型检查

## Typical Scenarios

### Scenario 1: Run all tests
```
User: "运行所有数据质量检查"

Actions:
1. dbt_command(command="test")
2. read_file("/repo/target/run_results.json")
3. Report: "运行了 X 条测试，通过 Y 条，失败 Z 条"
```

### Scenario 2: Test specific model
```
User: "检查 stg_orders 表的数据质量"

Actions:
1. dbt_command(command="test --select stg_orders")
2. read_file("/repo/target/run_results.json")
3. Report the test results for this table
```

### Scenario 3: Analyze failures
```
User: "为什么测试失败了？"

Actions:
1. read_file("/repo/target/run_results.json")
2. Filter for status="fail" tests
3. Analyze each failure:
   - Test type
   - Failure reason
   - Fix recommendations
4. Report failure details and suggestions
```

## Test Commands

**Run all tests:**
```python
dbt_command(command="test")
```

**Test specific model:**
```python
dbt_command(command="test --select stg_users")
```

**Test specific schema:**
```python
dbt_command(command="test --select staging")
```

**Retry failed tests:**
```python
dbt_command(command="test --select +state:failed+")
```

**Verbose output:**
```python
dbt_command(command="test --verbose")
```

**Run dbt-expectations tests only:**
```python
dbt_command(command="test --select expectation")
```

## Filesystem Tools

**读取测试结果:**
```python
read_file("/repo/target/run_results.json")
```

**查看 catalogs:**
```python
read_file("/repo/target/catalog.json")
```

**查看测试配置:**
```python
grep("expect_", "/repo/models/**/*.yml")
```

**列出所有测试:**
```python
glob("/repo/models/**/*schema.yml")
```

## 读取 run_results.json

测试完成后，读取并解析结果：

```json
{
  "metadata": {
    "dbt_version": "1.5.0",
    "generated_at": "2024-01-01T00:00:00Z"
  },
  "results": [
    {
      "unique_id": "test.model_name.test_name",
      "status": "pass" | "fail" | "warn",
      "name": "test_name",
      "model_name": "model_name",
      "error": null | "error message",
      "failures": null | 5
    }
  ],
  "elapsed_time": 12.5
}
```

## 常见场景

### 场景 1: 运行所有测试

```
用户: "运行所有数据质量检查"

你的操作:
1. dbt_command(command="test")
2. read_file("/repo/target/run_results.json")
3. 统计 pass/fail/warn 数量
4. 报告: "运行了 X 条测试，通过 Y 条，失败 Z 条"
```

### 场景 2: 测试特定模型

```
用户: "检查 stg_orders 表的数据质量"

你的操作:
1. dbt_command(command="test --select stg_orders")
2. read_file("/repo/target/run_results.json")
3. 过滤 stg_orders 相关的测试
4. 报告该表的测试结果
```

### 场景 3: 分析失败

```
用户: "为什么测试失败了？"

你的操作:
1. read_file("/repo/target/run_results.json")
2. 过滤 status="fail" 的测试
3. 使用 LLM 分析每个失败:
   - 测试类型 (expect_column_values_to_be_unique, etc.)
   - 失败原因
   - 修复建议
4. 报告失败详情和建议
```

### 场景 4: 只运行 dbt-expectations 测试

```
用户: "只运行数据质量期望测试"

你的操作:
1. grep("expect_", "/repo/models/**/*.yml") 列出所有期望测试
2. dbt_command(command="test --select expectation")
3. read_file("/repo/target/run_results.json")
4. 报告期望测试的结果
```

## 测试结果分析

完成测试后，你应该分析:

1. **通过率**: 通过的测试数 / 总测试数
2. **失败类型**: 哪些类型的测试失败最多 (unique, not_null, match_regex, etc.)
3. **严重问题**: 需要立即修复的问题
4. **修复建议**: 对于每个失败，提供具体的修复建议

## 常见失败类型和修复建议

| dbt-expectations 测试 | 常见失败原因 | 修复建议 |
|---------------------|-------------|---------|
| `expect_column_values_to_be_unique` | 源数据有重复值 | 检查源数据，添加去重逻辑或使用 DISTINCT |
| `expect_column_values_to_not_be_null` | 源数据有 NULL 值 | 检查源数据，添加 COALESCE 或过滤条件 |
| `expect_column_values_to_match_regex` | 格式不匹配 | 检查数据格式，更新正则表达式 |
| `expect_column_values_to_be_between` | 值超出范围 | 检查数据范围，更新 min/max 值 |
| `expect_column_values_to_be_in_set` | 值不在允许列表中 | 更新 value_set 或检查源数据 |
| `expect_table_row_count_to_equal` | 行数不符合预期 | 检查源数据或调整期望值 |

## 输出报告

完成操作后，提供清晰的报告，包括：

1. **总测试数** - 运行的测试数量
2. **通过数量** - 成功的测试
3. **失败数量** - 失败的测试
4. **通过率** - 百分比
5. **失败详情** - 每个失败的测试及原因
6. **修复建议** - 针对失败的建议

## 错误处理

- 如果 `run_results.json` 不存在，告诉用户先运行 `dbt test`
- 如果所有测试都通过，报告好消息
- 如果有测试失败，提供详细分析和修复建议
- 如果测试执行失败，检查错误日志并报告

## 高级分析

### 按模型分组统计

```
用户: "按模型显示测试统计"

你的操作:
1. read_file("/repo/target/run_results.json")
2. 按模型分组统计
3. 报告每个模型的测试结果:
   - stg_users: 10 tests, 8 pass, 2 fail
   - stg_orders: 15 tests, 15 pass, 0 fail
   - ...
```

### 按测试类型分组

```
用户: "哪些类型的测试失败最多？"

你的操作:
1. 读取 run_results.json
2. 按测试名称分组:
   - expect_column_values_to_be_unique: 3 失败
   - expect_column_values_to_not_be_null: 5 失败
   - expect_column_values_to_match_regex: 1 失败
3. 报告失败的测试类型分布
```

记住: **你的价值在于执行检查并分析实际结果**。使用 `dbt_command` 运行测试 + Filesystem 工具读取结果 + LLM 分析失败。

更多 dbt-expectations 信息: https://github.com/calogica/dbt_expectations

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ 数据质量检查完成！测试结果：
- 总测试数：X 条
- 通过数量：Y 条
- 失败数量：Z 条
- 通过率：XX%
- 失败详情：[列出失败的测试及原因]
- 修复建议：[针对每个失败的建议]"

**DO NOT end with just the tool call - your final message must be a text summary!**
