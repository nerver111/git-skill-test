{% macro visualize_lineage(model_name=none, format='mermaid') -%}
  {%- set visualization = [] -%}

  {#-- Helper to generate Mermaid flowchart --#}
  {%- macro generate_mermaid(model_node, visited=none) -%}
    {%- if visited is none -%}
      {%- set visited = [] -%}
    {%- endif -%}

    {%- set lines = [] -%}
    {%- set model_key = model_node.unique_id -%}

    {#-- Avoid cycles --#}
    {%- if model_key in visited -%}
      {{ return(lines) }}
    {%- endif -%}
    {%- set _ = visited.append(model_key) -%}

    {#-- Add node --#}
    {%- set node_label = model_node.name ~ '<br>' ~ model_node.resource_type -%}
    {{ lines.append('  ' ~ model_node.unique_id ~ '[' ~ node_label ~ ']') }}

    {#-- Add edges to dependencies --#}
    {%- for dep_id in model_node.depends_on.nodes -%}
      {%- set dep_node = graph.nodes.get(dep_id) -%}
      {%- if dep_node and dep_node.resource_type == 'model' -%}
        {{ lines.append('  ' ~ dep_id ~ ' --> ' ~ model_node.unique_id) }}
        {#-- Recursively process dependencies --#}
        {%- set dep_lines = generate_mermaid(dep_node, visited) -%}
        {%- for line in dep_lines -%}
          {{ lines.append(line) }}
        {%- endfor -%}
      {%- elif dep_node and dep_node.resource_type == 'source' -%}
        {#-- Add source node --#}
        {{ lines.append('  ' ~ dep_id ~ '[' ~ dep_node.name ~ '<br>source]') }}
        {{ lines.append('  ' ~ dep_id ~ ' --> ' ~ model_node.unique_id) }}
      {%- endif -%}
    {%- endfor -%}

    {{ return(lines) }}
  {%- endmacro -%}

  {#-- Helper to generate JSON --#}
  {%- macro generate_json(model_node, visited=none) -%}
    {%- if visited is none -%}
      {%- set visited = [] -%}
    {%- endif -%}

    {%- set model_key = model_node.unique_id -%}

    {%- if model_key in visited -%}
      {{ return(none) }}
    {%- endif -%}
    {%- set _ = visited.append(model_key) -%}

    {%- set node_data = {
      'unique_id': model_node.unique_id,
      'name': model_node.name,
      'resource_type': model_node.resource_type,
      'database': model_node.database,
      'schema': model_node.schema,
      'dependencies': [],
      'dependents': []
    } -%}

    {#-- Add dependencies --#}
    {%- for dep_id in model_node.depends_on.nodes -%}
      {%- set dep_node = graph.nodes.get(dep_id) -%}
      {%- if dep_node -%}
        {{ node_data['dependencies'].append({
          'unique_id': dep_id,
          'name': dep_node.name,
          'resource_type': dep_node.resource_type
        }) }}

        {#-- Recursively process dependencies --#}
        {%- if dep_node.resource_type == 'model' -%}
          {%- set dep_data = generate_json(dep_node, visited) -%}
          {%- if dep_data -%}
            {#-- Store for later processing --#}
          {%- endif -%}
        {%- endif -%}
      {%- endif -%}
    {%- endfor -%}

    {#-- Find dependents --#}
    {%- for node_id, node in graph.nodes.items() -%}
      {%- if node.resource_type == 'model' and model_node.unique_id in node.depends_on.nodes -%}
        {{ node_data['dependents'].append({
          'unique_id': node.unique_id,
          'name': node.name,
          'resource_type': node.resource_type
        }) }}
      {%- endif -%}
    {%- endfor -%}

    {{ return(node_data) }}
  {%- endmacro -%}

  {#-- Generate visualization based on format --#}
  {%- if format == 'mermaid' -%}
    {{ visualization.append('```mermaid') }}
    {{ visualization.append('graph TD') }}

    {#-- Define styles --#}
    {{ visualization.append('  classDef model fill:#e1f5fe,stroke:#01579b,stroke-width:2px;') }}
    {{ visualization.append('  classDef source fill:#f3e5f5,stroke:#4a148c,stroke-width:2px;') }}
    {{ visualization.append('') }}

    {%- if model_name -%}
      {#-- Single model lineage --#}
      {%- set model = graph.nodes.values() | selectattr('name', 'equalto', model_name) | selectattr('resource_type', 'equalto', 'model') | first -%}

      {%- if model -%}
        {%- set visited = [] -%}
        {%- set mermaid_lines = generate_mermaid(model, visited) -%}
        {%- for line in mermaid_lines -%}
          {{ visualization.append(line) }}
        {%- endfor -%}

        {#-- Apply styles --#}
        {%- for node_id in visited -%}
          {%- if 'model.' in node_id -%}
            {{ visualization.append('  class ' ~ node_id ~ ' model;') }}
          {%- elif 'source.' in node_id -%}
            {{ visualization.append('  class ' ~ node_id ~ ' source;') }}
          {%- endif -%}
        {%- endfor -%}
      {%- else -%}
        {{ exceptions.raise_compiler_error("Model not found: " ~ model_name) }}
      {%- endif -%}
    {%- else -%}
      {#-- Full project lineage --#}
      {%- set all_models = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | list -%}
      {%- set visited = [] -%}

      {%- for model in all_models -%}
        {%- if model.unique_id not in visited -%}
          {%- set mermaid_lines = generate_mermaid(model, visited) -%}
          {%- for line in mermaid_lines -%}
            {{ visualization.append(line) }}
          {%- endfor -%}
        {%- endif -%}
      {%- endfor -%}
    {%- endif -%}

    {{ visualization.append('```') }}

  {%- elif format == 'json' -%}
    {{ visualization.append('{') }}
    {{ visualization.append('  "lineage": {') }}

    {%- if model_name -%}
      {#-- Single model JSON --#}
      {%- set model = graph.nodes.values() | selectattr('name', 'equalto', model_name) | selectattr('resource_type', 'equalto', 'model') | first -%}

      {%- if model -%}
        {%- set data = generate_json(model, visited=[]) -%}
        {{ visualization.append('    "' ~ model_name ~ '": {') }}
        {{ visualization.append('      "unique_id": "' ~ data.unique_id ~ '",') }}
        {{ visualization.append('      "resource_type": "' ~ data.resource_type ~ '",') }}
        {{ visualization.append('      "database": "' ~ data.database ~ '",') }}
        {{ visualization.append('      "schema": "' ~ data.schema ~ '",') }}
        {{ visualization.append('      "dependencies": [') }}

        {%- for i, dep in enumerate(data.dependencies) -%}
          {{ visualization.append('        {"unique_id": "' ~ dep.unique_id ~ '", "name": "' ~ dep.name ~ '", "type": "' ~ dep.resource_type ~ '"}' ~ (',' if i < data.dependencies|length - 1 else '')) }}
        {%- endfor -%}

        {{ visualization.append('      ],') }}
        {{ visualization.append('      "dependents": [') }}

        {%- for i, dep in enumerate(data.dependents) -%}
          {{ visualization.append('        {"unique_id": "' ~ dep.unique_id ~ '", "name": "' ~ dep.name ~ '", "type": "' ~ dep.resource_type ~ '"}' ~ (',' if i < data.dependents|length - 1 else '')) }}
        {%- endfor -%}

        {{ visualization.append('      ]') }}
        {{ visualization.append('    }') }}
      {%- else -%}
        {{ exceptions.raise_compiler_error("Model not found: " ~ model_name) }}
      {%- endif -%}
    {%- else -%}
      {#-- Project JSON --#}
      {{ visualization.append('    "models": [') }}

      {%- set all_models = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | list -%}
      {%- for i, model in enumerate(all_models) -%}
        {{ visualization.append('      {') }}
        {{ visualization.append('        "unique_id": "' ~ model.unique_id ~ '",') }}
        {{ visualization.append('        "name": "' ~ model.name ~ '",') }}
        {{ visualization.append('        "database": "' ~ model.database ~ '",') }}
        {{ visualization.append('        "schema": "' ~ model.schema ~ '",') }}
        {{ visualization.append('        "dependencies": ' ~ model.depends_on.nodes | length) }}
        {{ visualization.append('      }' ~ (',' if i < all_models|length - 1 else '')) }}
      {%- endfor -%}

      {{ visualization.append('    ]') }}
    {%- endif -%}

    {{ visualization.append('  }') }}
    {{ visualization.append('}') }}

  {%- else -%}
    {{ exceptions.raise_compiler_error("Unsupported format: " ~ format ~ ". Supported formats: mermaid, json") }}
  {%- endif -%}

  {{ return(visualization | join('\n')) }}
{% endmacro %}
