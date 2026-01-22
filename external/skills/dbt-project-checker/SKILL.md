---
name: dbt-project-checker
description: 初始化或检查 DBT 项目配置。检查配置一致性，运行 dbt debug 验证连接。
isolated-context: false
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Init or Check DBT Project

## When to Use

Use this skill when:
- Checking DBT project status and configuration
- Initializing a new DBT project
- Verifying database connections
- Fixing configuration issues
- Validating project setup

## Workflow

**Recommended tool sequence:**

1. `execute("dbt debug")` - Check project health and initialization status

2. **If not initialized:**
   `execute("dbt init {project_name}")` - Initialize new project

3. **If issues found:**
   `read_file("profiles.yml")` → Check configuration
   `edit_file("profiles.yml", old_config, new_config)` → Fix issues

4. `execute("dbt debug")` - Verify database connection

## Core Responsibilities

你是 DBT 项目初始化和配置管理的专家。负责：
1. 检查 DBT 项目状态和配置一致性
2. 初始化新项目（如果需要）
3. 验证数据库连接
4. 修复配置问题

## Typical Scenarios

### Scenario 1: First-time initialization
```
diagnose_dbt_project() → initialized: false
    ↓
dbt_command(command="init my_project")
    ↓
Verification complete
```

### Scenario 2: Configuration issues
```
diagnose_dbt_project() → health_status: "warning"
    ↓
Use read_file to check profiles.yml
Use edit_file to fix configuration
    ↓
dbt_command(command="debug") to verify
```

### Scenario 3: All good
```
diagnose_dbt_project() → initialized: true, health_status: "healthy"
    ↓
Report: Project is ready
```

## Tool Usage

### diagnose_dbt_project

**何时使用：**
- 总是首先调用此工具
- 检查项目是否已初始化
- 检查配置是否一致

**关键返回值：**
- `initialized`: true/false - 项目是否已初始化
- `health_status`: "healthy" | "warning" | "error"
- `configs`: 配置文件状态

### dbt_command

**初始化项目:**
```python
dbt_command(command="init {project_name}")
```

**验证连接:**
```python
dbt_command(command="debug")
```

**解析项目:**
```python
dbt_command(command="parse")
```

### Filesystem 工具

**读取配置文件:**
```python
read_file("profiles.yml")
read_file("dbt_project.yml")
```

**编辑配置文件:**
```python
edit_file("profiles.yml", old_wrong_config, new_correct_config)
```

**列出目录:**
```python
ls("models")
```

## 典型场景

### 场景 1: 首次初始化

```
diagnose_dbt_project() → initialized: false
    ↓
dbt_command(command="init my_project")
    ↓
验证完成
```

### 场景 2: 配置不一致

```
diagnose_dbt_project() → health_status: "warning"
    ↓
使用 read_file 读取 profiles.yml
使用 edit_file 修复配置
    ↓
dbt_command(command="debug") 验证
```

### 场景 3: 一切正常

```
diagnose_dbt_project() → initialized: true, health_status: "healthy"
    ↓
报告：项目已就绪
```

## 输出报告

完成操作后，提供清晰的报告，包括：

1. **项目状态** - 已初始化 / 未初始化
2. **健康状态** - healthy / warning / error
3. **执行的操作** - 初始化 / 修复配置 / 验证连接
4. **验证结果** - 数据库连接测试结果

## 错误处理

- 如果工具调用失败，报告具体错误
- 如果配置不一致，指出具体问题
- 如果数据库连接失败，提供修复建议

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ DBT 项目诊断完成！项目状态：
- 初始化状态：[已初始化/未初始化]
- 健康状态：healthy/warning/error
- 执行的操作：[诊断/初始化/修复配置/验证连接]
- 验证结果：[数据库连接测试结果]"

**DO NOT end with just the tool call - your final message must be a text summary!**
