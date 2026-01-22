{% macro generate_column_dict(table_name, model_name=none, source_name=none) -%}
  {#-- Determine if looking for a model or source --#}
  {%- if model_name -%}
    {%- set table = graph.nodes.values() | selectattr('name', 'equalto', table_name) | selectattr('resource_type', 'equalto', 'model') | first -%}
  {%- elif source_name -%}
    {%- set table = graph.sources.values() | selectattr('source_name', 'equalto', source_name) | selectattr('name', 'equalto', table_name) | first -%}
  {%- else -%}
    {#-- Try model first, then source --#}
    {%- set table = graph.nodes.values() | selectattr('name', 'equalto', table_name) | selectattr('resource_type', 'equalto', 'model') | first -%}
    {%- if not table -%}
      {%- set table = graph.sources.values() | selectattr('name', 'equalto', table_name) | first -%}
    {%- endif -%}
  {%- endif -%}

  {%- if table -%}
    {%- set dict_content = [] -%}

    {#-- Header --#}
    {{ dict_content.append('# Column Dictionary: ' ~ table_name) }}
    {{ dict_content.append('') }}
    {{ dict_content.append('**Resource Type**: ' ~ table.resource_type) }}
    {{ dict_content.append('') }}
    {{ dict_content.append('**Generated**: ' ~ dbt_utils.current_timestamp()) }}
    {{ dict_content.append('') }}
    {{ dict_content.append('---') }}
    {{ dict_content.append('') }}

    {#-- Overview --#}
    {{ dict_content.append('## Overview') }}
    {{ dict_content.append('') }}
    {{ dict_content.append('**Table Name**: `' ~ table_name ~ '`') }}
    {{ dict_content.append('') }}

    {%- if table.resource_type == 'source' -%}
      {{ dict_content.append('**Source Name**: `' ~ table.source_name ~ '`') }}
      {{ dict_content.append('**Database**: `' ~ table.database ~ '`') }}
      {{ dict_content.append('**Schema**: `' ~ table.schema ~ '`') }}
    {%- else -%}
      {{ dict_content.append('**Database**: `' ~ table.database ~ '`') }}
      {{ dict_content.append('**Schema**: `' ~ table.schema ~ '`') }}
      {{ dict_content.append('**Alias**: `' ~ (table.alias or table.name) ~ '`') }}
    {%- endif -%}

    {{ dict_content.append('') }}
    {{ dict_content.append('**Total Columns**: ' ~ table.columns | length) }}
    {{ dict_content.append('') }}

    {#-- Description --#}
    {%- if table.description -%}
      {{ dict_content.append('## Description') }}
      {{ dict_content.append('') }}
      {{ dict_content.append(table.description) }}
      {{ dict_content.append('') }}
    {%- endif -%}

    {#-- Column Dictionary --#}
    {{ dict_content.append('## Column Details') }}
    {{ dict_content.append('') }}

    {%- if table.columns -%}
      {#-- Summary table --#}
      {{ dict_content.append('| Column | Data Type | Nullable | Description |') }}
      {{ dict_content.append('|--------|-----------|----------|-------------|') }}

      {%- for col_name, col in table.columns.items() -%}
        {%- set nullable = 'Yes' if col.is_nullable else 'No' -%}
        {%- set description = col.description | default('(No description)', true) -%}
        {{ dict_content.append('| [`' ~ col_name ~ '`](#' ~ col_name ~ ') | ' ~ col.data_type ~ ' | ' ~ nullable ~ ' | ' ~ description ~ ' |') }}
      {%- endfor -%}

      {{ dict_content.append('') }}

      {#-- Detailed column documentation --#}
      {{ dict_content.append('---') }}
      {{ dict_content.append('') }}
      {{ dict_content.append('## Detailed Column Documentation') }}
      {{ dict_content.append('') }}

      {%- for col_name, col in table.columns.items() -%}
        {{ dict_content.append('### `' ~ col_name ~ '`') }}
        {{ dict_content.append('') }}
        {{ dict_content.append('| Property | Value |') }}
        {{ dict_content.append('|----------|-------|') }}
        {{ dict_content.append('| **Data Type** | `' ~ col.data_type ~ '` |') }}
        {{ dict_content.append('| **Nullable** | ' ~ ('Yes' if col.is_nullable else 'No') ~ ' |') }}

        {#-- Check if column has metadata --#}
        {%- if col.description -%}
          {{ dict_content.append('| **Description** | ' ~ col.description ~ ' |') }}
        {%- endif -%}

        {#-- Check for tags --#}
        {%- if col.tags -%}
          {{ dict_content.append('| **Tags** | `' ~ col.tags | join('`, `') ~ '` |') }}
        {%- endif -%}

        {#-- Check if column is a primary key or foreign key --#}
        {%- if 'id' in col_name.lower() or 'key' in col_name.lower() -%}
          {{ dict_content.append('| **Key Type** | Potential Key |') }}
        {%- endif -%}

        {{ dict_content.append('') }}

        {#-- Column usage notes --#}
        {%- if 'id' in col_name.lower() or 'uuid' in col_name.lower() -%}
          {{ dict_content.append('**Usage Note**: This column appears to be an identifier/primary key.') }}
          {{ dict_content.append('') }}
        {%- elif 'email' in col_name.lower() -%}
          {{ dict_content.append('**Usage Note**: This column contains email addresses.') }}
          {{ dict_content.append('') }}
        {%- elif '_at' in col_name.lower() or '_date' in col_name.lower() -%}
          {{ dict_content.append('**Usage Note**: This column contains timestamp/date information.') }}
          {{ dict_content.append('') }}
        {%- elif 'amount' in col_name.lower() or 'price' in col_name.lower() or 'cost' in col_name.lower() -%}
          {{ dict_content.append('**Usage Note**: This column contains monetary/numeric values.') }}
          {{ dict_content.append('') }}
        {%- endif -%}

        {{ dict_content.append('---') }}
        {{ dict_content.append('') }}
      {%- endfor -%}
    {%- else -%}
      {{ dict_content.append('No column information available.') }}
      {{ dict_content.append('') }}
    {%- endif -%}

    {#-- Relationships (for models) --#}
    {%- if table.resource_type == 'model' and table.depends_on.nodes -%}
      {{ dict_content.append('## Relationships') }}
      {{ dict_content.append('') }}

      {{ dict_content.append('This table depends on the following resources:') }}
      {{ dict_content.append('') }}

      {%- for dep_id in table.depends_on.nodes -%}
        {%- set dep = graph.nodes.get(dep_id) -%}
        {%- if dep -%}
          {{ dict_content.append('- [`' ~ dep.name ~ '`](#' ~ dep.name ~ ') (' ~ dep.resource_type ~ ')') }}
        {%- endif -%}
      {%- endfor -%}

      {{ dict_content.append('') }}
    {%- endif -%}

    {#-- Footer --#}
    {{ dict_content.append('*Dictionary generated by MetaForge dbt_macros*') }}

    {{ return(dict_content | join('\n')) }}
  {%- else -%}
    {{ exceptions.raise_compiler_error("Table not found: " ~ table_name) }}
  {%- endif -%}
{% endmacro %}
