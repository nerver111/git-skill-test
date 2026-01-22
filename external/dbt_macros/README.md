# MetaForge DBT Macros

**Version**: 1.0.0
**Last Updated**: 2025-12-24

MetaForge 全局共享 DBT 宏集合，为所有 DBT 项目提供标准化的 DDL 生成、质量检查、血缘追踪和文档生成能力。

---

## 📋 目录

- [概述](#概述)
- [宏分类](#宏分类)
- [部署方式](#部署方式)
- [使用示例](#使用示例)
- [宏参考](#宏参考)
- [最佳实践](#最佳实践)

---

## 🎯 概述

### 设计目标

- ✅ **统一管理**: 所有项目共享同一套宏，无需重复维护
- ✅ **自动部署**: 通过脚本自动部署到 `metaforge_home`
- ✅ **标准化**: 遵循 dbt 最佳实践和命名规范
- ✅ **可扩展**: 项目可以覆盖全局宏实现定制

### 架构设计

```
源码位置: metaforge_dtt/external/dbt_macros/
部署位置: metaforge_home/dbt_macros/
引用方式: {{ env_var('METAFORGE_HOME') }}/dbt_macros
```

---

## 📚 宏分类

### 1. DDL 生成宏 (`ddl_generation/`)

用于从 DBT 模型或 source 生成数据库 DDL 语句。

| 宏名称 | 功能说明 |
|--------|---------|
| `generate_table_ddl` | 生成单个表的 DDL |
| `generate_source_ddl` | 生成 source 的 DDL |
| `generate_schema_ddl` | 生成整个 schema 的 DDL |

### 2. 质量检查宏 (`quality_checks/`)

自动生成和执行数据质量测试。

| 宏名称 | 功能说明 |
|--------|---------|
| `generate_table_tests` | 为表生成质量测试 |
| `generate_column_tests` | 为列生成质量测试 |
| `run_quality_checks` | 执行批量质量检查 |

### 3. 血缘追踪宏 (`lineage_tracking/`)

提取和可视化数据血缘关系。

| 宏名称 | 功能说明 |
|--------|---------|
| `extract_lineage` | 提取模型血缘关系 |
| `visualize_lineage` | 可视化血缘关系 (mermaid/json) |
| `export_lineage_graph` | 导出血缘图文件 |

### 4. 文档生成宏 (`documentation/`)

自动生成模型文档和数据字典。

| 宏名称 | 功能说明 |
|--------|---------|
| `generate_model_docs` | 生成单个模型文档 |
| `generate_column_dict` | 生成字段字典 |
| `export_project_docs` | 导出整个项目文档 |

---

## 🚀 部署方式

### 自动部署（推荐）

#### 方式 1: 平台初始化

首次安装 MetaForge 时运行：

```bash
cd metaforge_dtt
./scripts/init_metaforge.sh
```

#### 方式 2: 项目创建时自动部署

创建新项目时自动检查并部署：

```python
from mf_core.utils.project_initializer import ensure_dbt_macros

ensure_dbt_macros()  # 自动部署 dbt_macros
```

#### 方式 3: 手动更新

更新到最新版本：

```bash
cd metaforge_dtt
./scripts/update_macros.sh
```

### 手动部署

```bash
# 复制到 metaforge_home
cp -r external/dbt_macros/* $METAFORGE_HOME/dbt_macros/
```

---

## 💡 使用示例

### 生成 DDL

```bash
# 生成单个表的 DDL
dbt run-operation generate_table_ddl \
  --args '{
    "table_name": "orders",
    "database_name": "my_db",
    "schema_name": "public"
  }' > ddl/orders.sql

# 生成 source 的 DDL
dbt run-operation generate_source_ddl \
  --args '{
    "source_name": "raw_data",
    "table_name": "orders"
  }' > ddl/sources_orders.sql

# 生成整个 schema 的 DDL
dbt run-operation generate_schema_ddl \
  --args '{
    "schema_name": "public"
  }' > ddl/public_schema.sql
```

### 质量检查

```bash
# 生成表的测试
dbt run-operation generate_table_tests \
  --args '{
    "table_name": "orders"
  }'

# 生成列的测试（基于模式匹配）
dbt run-operation generate_column_tests \
  --args '{
    "table_name": "orders",
    "column_patterns": ["id", "email", "amount"]
  }'

# 运行质量检查
dbt run-operation run_quality_checks \
  --args '{
    "table_names": ["orders", "customers"]
  }'
```

### 血缘追踪

```bash
# 提取血缘关系
dbt run-operation extract_lineage \
  --args '{
    "model_name": "fct_orders"
  }'

# 可视化血缘 (mermaid 格式)
dbt run-operation visualize_lineage \
  --args '{
    "model_name": "fct_orders",
    "format": "mermaid"
  }' > docs/lineage.mmd

# 导出血缘图
dbt run-operation export_lineage_graph \
  --args '{
    "model_name": "fct_orders",
    "format": "drawio"
  }'
```

### 文档生成

```bash
# 生成模型文档
dbt run-operation generate_model_docs \
  --args '{
    "model_name": "fct_orders"
  }' > docs/fct_orders.md

# 生成字段字典
dbt run-operation generate_column_dict \
  --args '{
    "table_name": "orders"
  }' > docs/orders_columns.md

# 导出整个项目文档
dbt run-operation export_project_docs \
  --args '{
    "output_path": "docs/models"
  }'
```

---

## 📖 宏参考

### DDL 生成宏详细说明

#### generate_table_ddl

**功能**: 生成单个表的 DDL 语句

**参数**:
- `table_name` (必需): 表名
- `database_name` (必需): 数据库名
- `schema_name` (必需): schema 名

**返回**: DDL SQL 语句

**示例**:
```sql
{{ dbt_macros.generate_table_ddl('orders', 'my_db', 'public') }}
```

#### generate_source_ddl

**功能**: 从 dbt source 生成 DDL

**参数**:
- `source_name` (必需): source 名称
- `table_name` (必需): 表名

**返回**: DDL SQL 语句

**示例**:
```sql
{{ dbt_macros.generate_source_ddl('raw_data', 'orders') }}
```

#### generate_schema_ddl

**功能**: 生成整个 schema 的所有 DDL

**参数**:
- `schema_name` (必需): schema 名

**返回**: 所有表的 DDL（合并）

**示例**:
```sql
{{ dbt_macros.generate_schema_ddl('public') }}
```

---

## 🎯 最佳实践

### 1. 项目配置

在每个项目的 `dbt_project.yml` 中配置宏路径：

```yaml
name: 'my_project'
version: '1.0.0'
config-version: 2

# 配置宏路径（重要）
macro-paths:
  - "macros"                                           # 项目特定宏（可选）
  - "{{ env_var('METAFORGE_HOME') }}/dbt_macros"       # 全局共享宏

# 其他配置...
model-paths: ["models"]
test-paths: ["tests"]
```

### 2. 命名规范

- **Staging 模型**: `stg_source__table_name`
- **Intermediate 模型**: `int_business_process`
- **Mart 模型**: `fct_*` (事实表) 或 `dim_*` (维度表)

### 3. 测试覆盖

- **关键字段**: 100% 测试覆盖 (unique, not_null)
- **业务字段**: 80% 测试覆盖
- **技术字段**: 基础测试

### 4. 文档维护

- 模型必须有描述
- 关键字段必须有注释
- 保持文档与代码同步

---

## 🔄 更新日志

### Version 1.0.0 (2025-12-24)

- ✅ 初始版本发布
- ✅ 实现基础 DDL 生成宏
- ✅ 实现质量检查宏
- ✅ 实现血缘追踪宏
- ✅ 实现文档生成宏

---

## 📞 支持

如有问题或建议，请联系 MetaForge 团队。

---

## 📄 许可证

Copyright © 2025 MetaForge. All rights reserved.
