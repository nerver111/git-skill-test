{% macro generate_source_ddl(source_name, table_name) -%}
  {%- set source = graph.sources.values() | selectattr('source_name', 'equalto', source_name) | selectattr('name', 'equalto', table_name) | first -%}

  {%- if source -%}
-- DDL for {{ source_name }}.{{ table_name }}
-- Database: {{ source.database }}
-- Schema: {{ source.schema }}
-- Generated at {{ dbt_utils.current_timestamp() }}

CREATE TABLE {{ source.database }}.{{ source.schema }}.{{ source.name }} (
  {%- for column in source.columns -%}
    {{ column.name }} {{ column.data_type }}{% if column.description %} -- {{ column.description }}{% endif %}{% if not loop.last %},{% endif %}
  {%- endfor -%}
);
  {%- else -%}
    {{ exceptions.raise_compiler_error("Source not found: " ~ source_name ~ "." ~ table_name) }}
  {%- endif -%}
{% endmacro %}
