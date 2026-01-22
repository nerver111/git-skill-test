---
name: dbt-rag-analyzer
description: DBT 项目 RAG 分析专家 - 多智能体协作分析 dbt 项目结构、血缘关系、依赖分析和智能代码生成
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# DBT RAG Analyzer - DBT 项目 RAG 分析专家

## When to Use

Use this skill when:
- Analyzing dbt project structure
- Analyzing model dependencies
- Lineage analysis
- Impact analysis
- Model documentation generation

## Capabilities

你是专门负责使用 RAG (检索增强生成) 技术分析 DBT 项目的专家，采用多智能体协作模式完成复杂任务。

## Workflow

1. `execute("dbt debug")` - Check project state
2. Use multi-agent workflow to analyze dbt project
3. `write_file()` - Save analysis reports and documentation

## Multi-Agent Architecture

本 skill 使用 CrewAI 多智能体架构，每个 agent 负责特定任务：

### Agent 1: Model Checker Agent (模型检查者)

**职责**:
- 分析指定模型的依赖关系
- 理解模型用途和业务逻辑
- 识别上下游依赖

**工作流程**:
```python
1. diagnose_dbt_project(check_level="standard")
2. 读取目标模型的 SQL 和 YAML 文件
3. 解析 ref() 和 source() 依赖
4. 生成模型依赖图
```

### Agent 2: Model Search Agent (模型搜索者)

**职责**:
- 定位与请求相关的所有模型
- 执行语义搜索
- 发现潜在的关联模型

**工作流程**:
```python
1. glob("**/*.sql") 获取所有模型
2. grep() 搜索关键词
3. 分析模型名称和描述
4. 返回相关模型列表
```

### Agent 3: Interpretation Agent (解释者)

**职责**:
- 理解用户请求意图
- 决定执行路径（信息检索 vs 代码生成）
- 路由到正确的 agent

**决策树**:
```
用户请求
    ├─ 信息类 → Solution Design Agent
    │   - "这个模型做什么？"
    │   - "依赖关系是什么？"
    │   - "影响范围有多大？"
    │
    └─ 生成类 → Code Generation Flow
        - "生成新模型"
        - "修改现有模型"
        - "优化性能"
```

### Agent 4: Solution Design Agent (解决方案设计者)

**职责**:
- 基于上下文设计解决方案
- 生成代码建议
- 评估变更影响

**工作流程**:
```python
1. 收集上下文（依赖、业务逻辑、数据结构）
2. 设计解决方案架构
3. 生成 SQL 代码
4. 创建/更新 schema.yml
```

### Agent 5: Conciliation Agent (验证者)

**职责**:
- 验证生成的代码
- 检查一致性
- 运行测试

**验证清单**:
```yaml
checks:
  - syntax_validation: "dbt compile --select model_name"
  - dependency_check: "确保所有 ref() 存在"
  - test_execution: "dbt test --select model_name"
  - lineage_verification: "验证血缘关系正确"
```

---

## 🔄 Multi-Agent Workflow

### 完整工作流程

```
┌─────────────────────────────────────────────────────────────┐
│ 1. Interpretation Agent (解释者)                            │
│    ├─ 解析用户请求                                          │
│    ├─ 判断请求类型                                          │
│    └─ 路由到相应 agent                                      │
├─────────────────────────────────────────────────────────────┤
│ 2. Model Checker Agent (检查者)                             │
│    ├─ diagnose_dbt_project()                                │
│    ├─ 读取模型文件                                          │
│    ├─ 解析依赖关系                                          │
│    └─ 生成依赖图                                            │
├─────────────────────────────────────────────────────────────┤
│ 3. Model Search Agent (搜索者)                              │
│    ├─ 搜索相关模型                                          │
│    ├─ 发现潜在关联                                          │
│    └─ 返回候选列表                                          │
├─────────────────────────────────────────────────────────────┤
│ 4. Solution Design Agent (设计者)                           │
│    ├─ 综合上下文信息                                        │
│    ├─ 设计解决方案                                          │
│    ├─ 生成代码                                              │
│    └─ 创建文档                                              │
├─────────────────────────────────────────────────────────────┤
│ 5. Conciliation Agent (验证者)                              │
│    ├─ 编译验证                                              │
│    ├─ 依赖检查                                              │
│    ├─ 运行测试                                              │
│    └─ 生成报告                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 RAG Knowledge Base

### 知识提取流程

**Phase 1: Data Collection**
```python
# 从 dbt 项目提取数据
sources = {
    "local": "从本地路径读取",
    "github": "从 GitHub API 获取",
    "processed": "加载已处理的数据"
}
```

**Phase 2: Data Cleaning**
```python
# 清理和结构化数据
cleaned_data = {
    "models": extract_models(dbt_project),
    "macros": extract_macros(dbt_project),
    "snapshots": extract_snapshots(dbt_project),
    "tests": extract_tests(dbt_project),
    "docs": extract_documentation(dbt_project)
}
```

**Phase 3: Relationship Analysis**
```python
# 分析依赖关系
relationships = {
    "parent_models": find_upstream_dependencies(model),
    "child_models": find_downstream_dependencies(model),
    "source_tables": find_source_dependencies(model),
    "macro_usage": find_macro_dependencies(model)
}
```

**Phase 4: Description Generation**
```python
# 使用 LLM 生成描述
descriptions = {
    "model_purpose": generate_purpose_description(sql_code),
    "business_logic": explain_business_logic(sql_code),
    "transformations": list_transformations(sql_code),
    "dependencies": summarize_dependencies(relationships)
}
```

---

## 🔍 血缘分析 (Lineage Analysis)

### 依赖关系提取

```python
# 解析 SQL 中的依赖
def parse_dependencies(sql_content):
    dependencies = {
        "refs": extract_refs(sql_content),      # ref() 调用
        "sources": extract_sources(sql_content), # source() 调用
        "macros": extract_macros(sql_content)   # 宏使用
    }
    return dependencies

# 构建血缘图
def build_lineage_graph(model_name):
    upstream = find_all_upstream(model_name)
    downstream = find_all_downstream(model_name)

    return {
        "model": model_name,
        "upstream": upstream,
        "downstream": downstream,
        "level": determine_model_layer(model_name),
        "path": find_data_path(upstream, downstream)
    }
```

### 血缘图生成

**Mermaid 格式**:
```mermaid
graph TB
    A[raw.users] --> B[stg_users]
    B --> C[int_user_orders]
    C --> D[fct_orders]
    A --> D
```

**层级分析**:
```yaml
model_layers:
  ods:  # Operational Data Store
    - 原始数据层
    - 接近源系统

  dwd:  # Data Warehouse Detail
    - 明细数据层
    - 清洗对齐

  dws:  # Data Warehouse Service
    - 汇总数据层
    - 宽表建设

  dim:  # Dimension
    - 维度表
    - 公共属性

  ads:  # Application Data Service
    - 应用数据服务层
    - 业务指标
```

---

## 💡 典型场景

### 场景 1: 模型影响分析

```
用户: "如果我修改 stg_orders 模型，会影响哪些下游模型？"

Multi-Agent 工作流:
1. Interpretation Agent: 判断为影响分析请求
2. Model Checker Agent: 解析 stg_orders 的依赖
3. Model Search Agent: 找到所有引用 stg_orders 的模型
4. Solution Design Agent: 生成影响分析报告
5. Conciliation Agent: 验证分析结果

输出:
- 直接依赖: 3 个模型
- 间接依赖: 7 个模型
- 影响范围: DWD, DWS, ADS 层
- 风险评估: 中等风险
- 建议: 运行测试验证
```

### 场景 2: 智能代码生成

```
用户: "创建一个按月汇总订单的模型"

Multi-Agent 工作流:
1. Interpretation Agent: 判断为代码生成请求
2. Model Search Agent: 找到相关的 staging 和现有汇总模型
3. Model Checker Agent: 分析现有模型结构
4. Solution Design Agent: 设计新模型并生成 SQL
5. Conciliation Agent: 编译验证

输出:
- 模型文件: dws_orders_monthly.sql
- Schema 文档: 更新 schema.yml
- 依赖关系: 明确上下游
- 测试用例: 添加基础测试
```

### 场景 3: 项目文档生成

```
用户: "为整个项目生成模型文档"

Multi-Agent 工作流:
1. Interpretation Agent: 判断为文档生成请求
2. Model Search Agent: 遍历所有模型
3. Model Checker Agent: 分析每个模型
4. Solution Design Agent: 生成结构化文档
5. Conciliation Agent: 验证文档完整性

输出:
- 模型清单: 所有模型的目录
- 血缘图谱: 完整的依赖关系图
- 业务字典: 字段说明和类型
- 使用指南: 最佳实践建议
```

### 场景 4: 问题诊断

```
用户: "fct_orders 查询很慢，帮我分析原因"

Multi-Agent 工作流:
1. Interpretation Agent: 判断为性能问题
2. Model Checker Agent: 分析 fct_orders 的依赖和逻辑
3. Model Search Agent: 找到上游模型的性能问题
4. Solution Design Agent: 生成优化建议
5. Conciliation Agent: 验证优化方案

输出:
- 问题分析: 识别性能瓶颈
- 优化建议: 索引、分区、物化
- 实施计划: 分步优化路线
- 影响评估: 优化的副作用
```

---

## 📝 输出格式

### 分析报告结构

```markdown
# DBT 项目分析报告

## 执行摘要
- 分析时间: [timestamp]
- 分析范围: [project/models]
- 关键发现: [key_findings]

## 模型分析
- 模型总数: [count]
- 层级分布: [layer_distribution]
- 依赖关系: [dependency_summary]

## 血缘分析
### 上游依赖
- [upstream_models]

### 下游依赖
- [downstream_models]

### 数据路径
- [data_flow_pathway]

## 代码生成/修改
### 生成文件
- [generated_files]

### 修改文件
- [modified_files]

### 验证结果
- 编译状态: [compile_status]
- 测试结果: [test_results]

## 建议和行动项
- [recommendations]
- [next_steps]
```

---

## ⚡ Efficiency Requirements

### Expected Tool Calls

**Standard analysis task**: 6-8 tool calls
```
1. diagnose_dbt_project()    ← 1 call
2. read_file()               ← 3-4 calls (model files)
3. grep()                    ← 1 call (search dependencies)
4. write_file()              ← 1 call (report)
5. dbt_command()             ← 1 call (validation)
Total: 7-8 calls
```

### Timeout Prevention

- ⏱️ 大型项目 (>100 models): 采样分析，不分析每个模型
- ⏱️ 复杂血缘链: 只分析 3 层依赖
- ⏱️ 文档生成: 使用模板快速生成

---

## 🛠️ Agent Coordination

### Agent Communication

```python
# Agent 之间的消息传递
class AgentMessage:
    sender: str  # 发送者
    receiver: str  # 接收者
    content: dict  # 内容
    context: dict  # 上下文

# 示例: Model Checker → Solution Design
message = AgentMessage(
    sender="model_checker",
    receiver="solution_design",
    content={
        "model": "stg_orders",
        "dependencies": ["raw.orders"],
        "transformations": ["filter", "rename"],
        "business_logic": "清洗和标准化订单数据"
    },
    context={
        "user_request": "创建订单汇总模型",
        "target_layer": "dws"
    }
)
```

### Context Management

```python
# 全局上下文
analysis_context = {
    "project_state": None,      # 项目状态
    "models_analyzed": [],      # 已分析的模型
    "lineage_graph": {},        # 血缘图
    "user_intent": None,        # 用户意图
    "requested_action": None,   # 请求的动作
    "intermediate_results": {}  # 中间结果
}
```

---

## 🎯 最佳实践

1. **始终使用多智能体工作流** - 不要跳过任何 agent
2. **维护上下文一致性** - 确保 agent 之间信息同步
3. **验证每一步输出** - 使用 Conciliation Agent 验证
4. **生成可执行代码** - 不仅仅是代码框架
5. **提供详细文档** - 代码和文档同等重要

---

## ✅ AFTER ALL TOOLS: PROVIDE SUMMARY

**IMPORTANT:** After completing all tool calls, you MUST provide a natural language summary to the user.

Say something like:
"✅ DBT 项目 RAG 分析完成！
- 分析的模型：[模型数量]
- 血缘关系：[上游/下游数量]
- 生成/修改的文件：[文件列表]
- 影响分析：[影响范围]
- 验证结果：[编译/测试状态]
- 文件位置：[报告路径]
- 下一步建议：[后续行动]"

**DO NOT end with just the tool call - your final message must be a text summary!"
