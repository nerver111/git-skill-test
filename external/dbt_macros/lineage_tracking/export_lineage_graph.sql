{% macro export_lineage_graph(model_name=none, format='drawio', output_path=none) -%}
  {%- set export_content = [] -%}

  {#-- Helper function to generate drawio XML --#}
  {%- macro generate_drawio_xml(model_node, visited=none, depth=0) -%}
    {%- if visited is none -%}
      {%- set visited = [] -%}
    {%- endif -%}

    {%- set model_key = model_node.unique_id -%}

    {#-- Avoid cycles --#}
    {%- if model_key in visited -%}
      {{ return([]) }}
    {%- endif -%}
    {%- set _ = visited.append(model_key) -%}

    {#-- Calculate position based on depth --#}
    {%- set x = 100 + (depth * 250) -%}
    {%- set y = 100 + (visited | length * 100) -%}

    {%- set lines = [] -%}

    {#-- Add node --#}
    {{ lines.append('    <mxCell id="' ~ model_node.unique_id ~ '" value="') }}
    {{ lines.append('&lt;b&gt;' ~ model_node.name ~ '&lt;/b&gt;&lt;br&gt;' ~ model_node.resource_type) }}
    {{ lines.append('&lt;br&gt;' ~ model_node.database ~ '.' ~ model_node.schema) }}
    {{ lines.append('" vertex="1" parent="1"&gt;') }}
    {{ lines.append('      <mxGeometry x="' ~ x ~ '" y="' ~ y ~ '" width="200" height="80" as="geometry"/&gt;') }}
    {{ lines.append('    &lt;/mxCell&gt;') }}

    {#-- Add edges to dependencies --#}
    {%- for dep_id in model_node.depends_on.nodes -%}
      {%- set dep_node = graph.nodes.get(dep_id) -%}
      {%- if dep_node -%}
        {#-- Create edge --#}
        {{ lines.append('    <mxCell id="' ~ dep_id ~ '_to_' ~ model_node.unique_id ~ '" edge="1" parent="1" source="' ~ dep_id ~ '" target="' ~ model_node.unique_id ~ '"&gt;') }}
        {{ lines.append('      <mxGeometry relative="1" as="geometry"/&gt;') }}
        {{ lines.append('    &lt;/mxCell&gt;') }}

        {#-- Recursively process dependencies --#}
        {%- if dep_node.resource_type == 'model' -%}
          {%- set dep_lines = generate_drawio_xml(dep_node, visited, depth + 1) -%}
          {%- for line in dep_lines -%}
            {{ lines.append(line) }}
          {%- endfor -%}
        {%- elif dep_node.resource_type == 'source' -%}
          {#-- Add source node --#}
          {%- set source_x = x - 250 -%}
          {{ lines.append('    <mxCell id="' ~ dep_id ~ '" value="') }}
          {{ lines.append('&lt;b&gt;' ~ dep_node.name ~ '&lt;/b&gt;&lt;br&gt;source') }}
          {{ lines.append('" vertex="1" parent="1"&gt;') }}
          {{ lines.append('      <mxGeometry x="' ~ source_x ~ '" y="' ~ y ~ '" width="200" height="80" as="geometry"/&gt;') }}
          {{ lines.append('    &lt;/mxCell&gt;') }}
        {%- endif -%}
      {%- endif -%}
    {%- endfor -%}

    {{ return(lines) }}
  {%- endmacro -%}

  {#-- Generate drawio file header --#}
  {{ export_content.append('&lt;?xml version="1.0" encoding="UTF-8"?&gt;') }}
  {{ export_content.append('&lt;mxfile host="dbt" modified="' ~ dbt_utils.current_timestamp() ~ '" agent="dbt_macros.export_lineage_graph" version="1.0"&gt;') }}
  {{ export_content.append('  &lt;diagram&gt;') }}
  {{ export_content.append('    <mxGraphModel dx="1422" dy="794" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="850" pageHeight="1100" math="0" shadow="0"&gt;') }}
  {{ export_content.append('      <root&gt;') }}
  {{ export_content.append('        <mxCell id="0"/&gt;') }}
  {{ export_content.append('        <mxCell id="1" parent="0"/&gt;') }}

  {#-- Generate graph content --#}
  {%- if model_name -%}
    {#-- Single model graph --#}
    {%- set model = graph.nodes.values() | selectattr('name', 'equalto', model_name) | selectattr('resource_type', 'equalto', 'model') | first -%}

    {%- if model -%}
      {%- set visited = [] -%}
      {%- set graph_lines = generate_drawio_xml(model, visited, depth=0) -%}
      {%- for line in graph_lines -%}
        {{ export_content.append(line) }}
      {%- endfor -%}
    {%- else -%}
      {{ exceptions.raise_compiler_error("Model not found: " ~ model_name) }}
    {%- endif -%}
  {%- else -%}
    {#-- Full project graph --#}
    {%- set all_models = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | list -%}
    {%- set visited = [] -%}

    {%- for model in all_models -%}
      {%- if model.unique_id not in visited -%}
        {%- set graph_lines = generate_drawio_xml(model, visited, depth=0) -%}
        {%- for line in graph_lines -%}
          {{ export_content.append(line) }}
        {%- endfor -%}
      {%- endif -%}
    {%- endfor -%}
  {%- endif -%}

  {#-- Generate drawio file footer --#}
  {{ export_content.append('      &lt;/root&gt;') }}
  {{ export_content.append('    &lt;/mxGraphModel&gt;') }}
  {{ export_content.append('  &lt;/diagram&gt;') }}
  {{ export_content.append('&lt;/mxfile&gt;') }}

  {#-- Output path information --#}
  {{ export_content.append('') }}
  {{ export_content.append('<!--') }}
  {{ export_content.append('Export Information:') }}
  {{ export_content.append('- Model: ' ~ (model_name if model_name else 'All Models')) }}
  {{ export_content.append('- Format: ' ~ format) }}
  {{ export_content.append('- Generated: ' ~ dbt_utils.current_timestamp()) }}

  {%- if output_path -%}
    {{ export_content.append('- Output Path: ' ~ output_path) }}
  {%- else -%}
    {{ export_content.append('- Output Path: Not specified (use --output to set)') }}
  {%- endif -%}

  {{ export_content.append('') }}
  {{ export_content.append('Usage:') }}
  {{ export_content.append('  dbt run-operation export_lineage_graph \\') }}
  {{ export_content.append('    --args \'{"model_name": "' ~ (model_name if model_name else '') ~ '", "format": "' ~ format ~ '", "output_path": "/path/to/lineage.drawio"}\' \\') }}
  {{ export_content.append('    > ' ~ (output_path if output_path else 'output.drawio')) }}
  {{ export_content.append('--&gt;') }}

  {{ return(export_content | join('\n')) }}
{% endmacro %}
