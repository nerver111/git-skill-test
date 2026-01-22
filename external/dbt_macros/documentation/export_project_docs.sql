{% macro export_project_docs(output_path='docs/models') -%}
  {%- set all_docs = [] -%}
  {%- set index_content = [] -%}

  {#-- Create index --#}
  {{ index_content.append('# MetaForge Project Documentation') }}
  {{ index_content.append('') }}
  {{ index_content.append('**Generated**: ' ~ dbt_utils.current_timestamp()) }}
  {{ index_content.append('') }}
  {{ index_content.append('---') }}
  {{ index_content.append('') }}

  {#-- Project Overview --#}
  {%- set all_models = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | list -%}
  {%- set all_sources = graph.sources.values() | list -%}
  {%- set all_tests = graph.nodes.values() | selectattr('resource_type', 'equalto', 'test') | list -%}

  {{ index_content.append('## Project Overview') }}
  {{ index_content.append('') }}
  {{ index_content.append('| Metric | Count |') }}
  {{ index_content.append('|--------|-------|') }}
  {{ index_content.append('| **Models** | ' ~ all_models | length ~ ' |') }}
  {{ index_content.append('| **Sources** | ' ~ all_sources | length ~ ' |') }}
  {{ index_content.append('| **Tests** | ' ~ all_tests | length ~ ' |') }}
  {{ index_content.append('') }}

  {#-- Models by Schema --#}
  {{ index_content.append('## Models by Schema') }}
  {{ index_content.append('') }}

  {%- set schemas = all_models | map(attribute='schema') | unique | list -%}

  {%- for schema in schemas | sort -%}
    {%- set schema_models = all_models | selectattr('schema', 'equalto', schema) | list -%}
    {{ index_content.append('### ' ~ schema ~ ' (' ~ schema_models | length ~ ' models)') }}
    {{ index_content.append('') }}
    {{ index_content.append('| Model | Columns | Dependencies |') }}
    {{ index_content.append('|-------|---------|--------------|') }}

    {%- for model in schema_models | sort(attribute='name') -%}
      {{ index_content.append('| [`' ~ model.name ~ '`](models/' ~ model.name ~ '.md) | ' ~ model.columns | length ~ ' | ' ~ model.depends_on.nodes | length ~ ' |') }}
    {%- endfor -%}

    {{ index_content.append('') }}
  {%- endfor -%}

  {#-- Sources --#}
  {{ index_content.append('## Sources') }}
  {{ index_content.append('') }}

  {%- if all_sources -%}
    {%- set source_names = all_sources | map(attribute='source_name') | unique | list -%}

    {%- for source_name in source_names | sort -%}
      {%- set source_tables = all_sources | selectattr('source_name', 'equalto', source_name) | list -%}
      {{ index_content.append('### ' ~ source_name) }}
      {{ index_content.append('') }}

      {%- for source in source_tables | sort(attribute='name') -%}
        {{ index_content.append('- [`' ~ source.name ~ '`](sources/' ~ source.source_name ~ '_' ~ source.name ~ '.md) - ' ~ source.database ~ '.' ~ source.schema) }}
      {%- endfor -%}

      {{ index_content.append('') }}
    {%- endfor -%}
  {%- else -%}
    {{ index_content.append('No sources defined.') }}
    {{ index_content.append('') }}
  {%- endif -%}

  {#-- Generate individual model docs --#}
  {{ index_content.append('---') }}
  {{ index_content.append('') }}
  {{ index_content.append('# Individual Model Documentation') }}
  {{ index_content.append('') }}

  {%- for model in all_models | sort(attribute='name') -%}
    {{ index_content.append('## [' ~ model.name ~ '](models/' ~ model.name ~ '.md)') }}
    {{ index_content.append('') }}

    {%- if model.description -%}
      {{ index_content.append(model.description[:200] ~ '...') }}
      {{ index_content.append('') }}
    {%- endif -%}

    {#-- Store model doc for separate output --#}
    {%- set model_doc = dbt_macros.generate_model_docs(model.name) -%}
    {{ all_docs.append({
      'path': output_path ~ '/models/' ~ model.name ~ '.md',
      'content': model_doc
    }) }}
  {%- endfor -%}

  {#-- Generate source docs --#}
  {{ index_content.append('---') }}
  {{ index_content.append('') }}
  {{ index_content.append('# Source Documentation') }}
  {{ index_content.append('') }}

  {%- for source in all_sources | sort(attribute='name') -%}
    {%- set source_dict = dbt_macros.generate_column_dict(source.name, source_name=source.source_name) -%}

    {{ index_content.append('## [' ~ source.source_name ~ '.' ~ source.name ~ '](sources/' ~ source.source_name ~ '_' ~ source.name ~ '.md)') }}
    {{ index_content.append('') }}

    {{ all_docs.append({
      'path': output_path ~ '/sources/' ~ source.source_name ~ '_' ~ source.name ~ '.md',
      'content': source_dict
    }) }}
  {%- endfor -%}

  {#-- Output instructions --#}
  {{ index_content.append('---') }}
  {{ index_content.append('') }}
  {{ index_content.append('# Export Summary') }}
  {{ index_content.append('') }}
  {{ index_content.append('This macro generates documentation for all models and sources in the project.') }}
  {{ index_content.append('') }}
  {{ index_content.append('## Files to Create') }}
  {{ index_content.append('') }}
  {{ index_content.append('- `README.md` - This index file') }}

  {%- for doc in all_docs -%}
    {{ index_content.append('- `' ~ doc.path ~ '`') }}
  {%- endfor -%}

  {{ index_content.append('') }}
  {{ index_content.append('## Usage Instructions') }}
  {{ index_content.append('') }}
  {{ index_content.append('To export documentation, run:') }}
  {{ index_content.append('') }}
  {{ index_content.append('```bash') }}
  {{ index_content.append('# Generate index') }}
  {{ index_content.append('dbt run-operation export_project_docs \\') }}
  {{ index_content.append('  --args \'{"output_path": "' ~ output_path ~ '"}\' \\') }}
  {{ index_content.append('  > ' ~ output_path ~ '/README.md') }}
  {{ index_content.append('') }}
  {{ index_content.append('# Generate individual model docs (example)') }}
  {{ index_content.append('dbt run-operation generate_model_docs \\') }}
  {{ index_content.append('  --args \'{"model_name": "your_model"}\' \\') }}
  {{ index_content.append('  > ' ~ output_path ~ '/models/your_model.md') }}
  {{ index_content.append('```') }}
  {{ index_content.append('') }}

  {#-- Return index content --#}
  {{ return(index_content | join('\n')) }}
{% endmacro %}
