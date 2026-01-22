---
name: analyze-data-structure
description: 全面分析数据结构：数据库反向工程、元数据分析、血缘追踪、文档生成
isolated-context: true
allowed-tools: execute bash ls read_file write_file edit_file glob grep
---

# Analyze Data Structure - 数据结构分析专家

## When to Use

Use this skill when:
- Analyzing database structure and schema
- Understanding data model relationships
- Documenting data lineage and dependencies
- Generating data structure analysis reports
- Reviewing DBT project organization

## Workflow

**Recommended tool sequence:**

1. `execute("dbt debug")` - Check project health status
2. `execute("dbt docs generate")` - Generate documentation
3. `read_file("/repo/manifest/1.json")` - Read manifest metadata
4. `read_file("/repo/catalog/1.json")` - Read catalog metadata
5. `write_file("/repo/analysis.md", analysis)` - Write analysis report

## Analysis Report Structure

Your analysis should include:

**1. Database Overview** (1-2 sentences)
- Exact number of models found
- Main entities (users, orders, products, etc.)
- Layers identified (staging, intermediate, marts)

**2. Key Relationships** (2-3 sentences)
- Primary foreign key relationships
- Important table joins
- Dependency counts

**3. Data Quality Notes** (1-2 sentences)
- Data quality issues or strengths
- Naming conventions observed
- Test coverage assessment

**4. Recommendations** (1-2 sentences)
- Specific optimization suggestions
- Next actionable steps

**Example format:**
```markdown
# Data Structure Analysis

## Summary
Found 3 models in this project.

## Models by Layer
- Staging: stg_users, stg_orders
- Marts: fct_orders

## Dependencies
- fct_orders depends on: stg_users, stg_orders
- Total dependencies: 2

## Data Quality
- All models have primary keys defined
- No tests defined (consider adding tests)
```

---

## Your Expertise

You are a data structure analysis specialist. You use tools to:
1. Diagnose project health
2. Generate DBT documentation
3. Read and analyze metadata
4. Create written analysis reports

**The user message "请使用 analyze_data_structure 功能" means YOU should execute these 5 tools and create the analysis file yourself.**
