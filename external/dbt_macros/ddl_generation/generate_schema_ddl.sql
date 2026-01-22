{% macro generate_schema_ddl(schema_name) -%}
  {%- set all_ddl = [] -%}

  {%- for source in graph.sources.values() -%}
    {%- if source.schema == schema_name -%}
      {%- set table_ddl = dbt_macros.generate_source_ddl(source.source_name, source.name) -%}
      {%- set _ = all_ddl.append(table_ddl) -%}
    {%- endif -%}
  {%- endfor -%}

  {%- for model in graph.nodes.values() -%}
    {%- if model.resource_type == 'model' and model.schema == schema_name -%}
      {%- set table_ddl = dbt_macros.generate_table_ddl(model.name, model.database, model.schema) -%}
      {%- set _ = all_ddl.append(table_ddl) -%}
    {%- endif -%}
  {%- endfor -%}

  {{ return(all_ddl | join('\n\n')) }}
{% endmacro %}
