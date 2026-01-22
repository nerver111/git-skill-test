{% macro generate_model_docs(model_name) -%}
  {%- set model = graph.nodes.values() | selectattr('name', 'equalto', model_name) | selectattr('resource_type', 'equalto', 'model') | first -%}

  {%- if model -%}
    {%- set docs = [] -%}

    {#-- Document header --#}
    {{ docs.append('# Model Documentation: ' ~ model_name) }}
    {{ docs.append('') }}
    {{ docs.append('**Unique ID**: `' ~ model.unique_id ~ '`') }}
    {{ docs.append('') }}
    {{ docs.append('**Generated**: ' ~ dbt_utils.current_timestamp()) }}
    {{ docs.append('') }}
    {{ docs.append('---') }}
    {{ docs.append('') }}

    {#-- Overview --#}
    {{ docs.append('## Overview') }}
    {{ docs.append('') }}
    {{ docs.append('| Property | Value |') }}
    {{ docs.append('|----------|-------|') }}
    {{ docs.append('| **Name** | ' ~ model.name ~ ' |') }}
    {{ docs.append('| **Resource Type** | ' ~ model.resource_type ~ ' |') }}
    {{ docs.append('| **Database** | `' ~ model.database ~ '` |') }}
    {{ docs.append('| **Schema** | `' ~ model.schema ~ '` |') }}
    {{ docs.append('| **Alias** | `' ~ (model.alias or model.name) ~ '` |') }}
    {{ docs.append('') }}

    {#-- Description --#}
    {%- if model.description -%}
      {{ docs.append('## Description') }}
      {{ docs.append('') }}
      {{ docs.append(model.description) }}
      {{ docs.append('') }}
    {%- endif -%}

    {#-- Dependencies --#}
    {{ docs.append('## Dependencies') }}
    {{ docs.append('') }}

    {%- if model.depends_on.nodes -%}
      {{ docs.append('This model depends on ' ~ model.depends_on.nodes | length ~ ' resources:') }}
      {{ docs.append('') }}

      {%- for dep_id in model.depends_on.nodes -%}
        {%- set dep_node = graph.nodes.get(dep_id) -%}
        {%- if dep_node -%}
          {{ docs.append('- **' ~ dep_node.name ~ '** (' ~ dep_node.resource_type ~ ')') }}
          {%- if dep_node.description -%}
            {{ docs.append('  - ' ~ dep_node.description[:100] ~ '...') }}
          {%- endif -%}
        {%- endif -%}
      {%- endfor -%}
    {%- else -%}
      {{ docs.append('This model has no dependencies (source model).') }}
    {%- endif -%}

    {{ docs.append('') }}

    {#-- Column Documentation --#}
    {{ docs.append('## Columns') }}
    {{ docs.append('') }}

    {%- if model.columns -%}
      {{ docs.append('| Column | Type | Description |') }}
      {{ docs.append('|--------|------|-------------|') }}

      {%- for col_name, col in model.columns.items() -%}
        {%- set description = col.description or '(No description)' -%}
        {{ docs.append('| `' ~ col_name ~ '` | ' ~ col.data_type ~ ' | ' ~ description ~ ' |') }}
      {%- endfor -%}
    {%- else -%}
      {{ docs.append('No column information available.') }}
    {%- endif -%}

    {{ docs.append('') }}

    {#-- Tests --#}
    {{ docs.append('## Tests') }}
    {{ docs.append('') }}

    {%- set model_tests = graph.nodes.values() | selectattr('resource_type', 'equalto', 'test') | selectattr('depends_on.nodes', 'contains', model.unique_id) | list -%}

    {%- if model_tests -%}
      {{ docs.append('This model has ' ~ model_tests | length ~ ' tests defined:') }}
      {{ docs.append('') }}

      {%- for test in model_tests -%}
        {{ docs.append('- **' ~ test.name ~ '**') }}
        {%- if test.description -%}
          {{ docs.append('  - ' ~ test.description) }}
        {%- endif -%}
        {{ docs.append('  - Test name: `' ~ test.test_metadata.name ~ '`') }}
      {%- endfor -%}
    {%- else -%}
      {{ docs.append('No tests defined for this model.') }}
    {%- endif -%}

    {{ docs.append('') }}

    {#-- Usage/Lineage --#}
    {{ docs.append('## Usage') }}
    {{ docs.append('') }}

    {#-- Find dependents --#}
    {%- set dependents = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | selectattr('depends_on.nodes', 'contains', model.unique_id) | list -%}

    {%- if dependents -%}
      {{ docs.append('This model is used by ' ~ dependents | length ~ ' other models:') }}
      {{ docs.append('') }}

      {%- for dep in dependents -%}
        {{ docs.append('- [`' ~ dep.name ~ '`](#' ~ dep.name ~ ')') }}
      {%- endfor -%}
    {%- else -%}
      {{ docs.append('This model is not used by any other models (leaf model).') }}
    {%- endif -%}

    {{ docs.append('') }}

    {#-- SQL Definition --#}
    {{ docs.append('## SQL Definition') }}
    {{ docs.append('') }}
    {{ docs.append('```sql') }}
    {{ docs.append('-- Raw SQL (may differ from actual compiled SQL)') }}
    {{ docs.append(model.raw_sql | default('-- SQL not available')) }}
    {{ docs.append('```') }}
    {{ docs.append('') }}

    {#-- Metadata --#}
    {{ docs.append('## Metadata') }}
    {{ docs.append('') }}
    {{ docs.append('| Key | Value |') }}
    {{ docs.append('|-----|-------|') }}
    {{ docs.append('| **Unique ID** | `' ~ model.unique_id ~ '` |') }}
    {{ docs.append('| **Package Name** | `' ~ model.package_name ~ '` |') }}
    {{ docs.append('| **Path** | `' ~ model.path ~ '` |') }}
    {{ docs.append('| **Original File Path** | `' ~ model.original_file_path ~ '` |') }}
    {{ docs.append('') }}

    {#-- Tags --#}
    {%- if model.tags -%}
      {{ docs.append('**Tags**: `' ~ model.tags | join('`, `') ~ '`') }}
      {{ docs.append('') }}
    {%- endif -%}

    {#-- Footer --#}
    {{ docs.append('---') }}
    {{ docs.append('') }}
    {{ docs.append('*Documentation generated by MetaForge dbt_macros*') }}

    {{ return(docs | join('\n')) }}
  {%- else -%}
    {{ exceptions.raise_compiler_error("Model not found: " ~ model_name) }}
  {%- endif -%}
{% endmacro %}
