{% macro generate_table_ddl(table_name, database_name, schema_name) -%}
  {% set relation = adapter.get_relation(database_name, schema_name, table_name) %}
  {%- if relation -%}
    {%- set columns = adapter.get_columns_in_relation(relation) -%}

-- DDL for {{ database_name }}.{{ schema_name }}.{{ table_name }}
-- Generated at {{ dbt_utils.current_timestamp() }}

CREATE TABLE {{ database_name }}.{{ schema_name }}.{{ table_name }} (
  {%- for col in columns -%}
    {{ col.name }} {{ col.data_type }}{% if not col.is_nullable %} NOT NULL{% endif %}{% if col.comment %} -- {{ col.comment }}{% endif %}{% if not loop.last %},{% endif %}
  {%- endfor -%}
);
  {%- else -%}
    {{ exceptions.raise_compiler_error("Table not found: " ~ database_name ~ "." ~ schema_name ~ "." ~ table_name) }}
  {%- endif -%}
{% endmacro %}
