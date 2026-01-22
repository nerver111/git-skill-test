---
name: web-search
description: Search the web using DuckDuckGo via the duckduckgo-search library. Provides web search capabilities without MCP dependencies. MIT licensed.
isolated-context: false
allowed-tools: execute, bash, read_file, write_file
---

# Web Search - DuckDuckGo Search Capability

## Overview

This skill provides web search functionality using the duckduckgo-search Python library, which queries DuckDuckGo search engine directly without requiring MCP servers or API keys.

## When to Use

Use this skill when:
- Searching the web for current information
- Finding documentation or resources
- Researching topics and concepts
- Getting latest news or updates
- Finding examples or tutorials
- Looking up API references
- Verifying information

## Installation

The duckduckgo-search library should be installed as a project dependency:

```bash
pip install "duckduckgo-search>=5.0.0"
```

## Workflow

1. **Formulate query** - Create effective search query
2. **Execute search** - Use DDGS library to get results
3. **Process results** - Extract relevant information
4. **Save output** - Store results if needed

## Usage

### Basic Text Search

```python
from duckduckgo_search import DDGS

ddgs = DDGS()
results = ddgs.text('your search query', max_results=5)

for result in results:
    print(f"Title: {result['title']}")
    print(f"URL: {result['link']}")
    print(f"Snippet: {result['body']}")
    print()
```

### News Search

```python
from duckduckgo_search import DDGS

ddgs = DDGS()
results = ddgs.news('search query', max_results=10)

for result in results:
    print(f"Title: {result['title']}")
    print(f"Date: {result.get('date', 'N/A')}")
    print(f"URL: {result['url']}")
    print()
```

## Search Query Tips

**Effective queries:**
- Be specific: "python async await tutorial" not "async"
- Use quotes: "exact phrase" for exact matches
- Include year: "javascript 2025 best practices"
- Add context: "docker compose vs docker swarm"

**Query examples:**
```python
# Good queries
"LangChain JSON output parser example"
"react hooks useEffect cleanup function"
"python requests timeout exception handling"
```

## Common Scenarios

### Search for Documentation

```python
from duckduckgo_search import DDGS

ddgs = DDGS()
results = ddgs.text('python requests library documentation', max_results=5)

for result in results:
    if 'docs.' in result['link'] or 'readthedocs.io' in result['link']:
        print(f"Documentation: {result['title']}")
        print(f"URL: {result['link']}\n")
```

### Search with Site Restriction

```python
from duckduckgo_search import DDGS

ddgs = DDGS()
# Search only specific sites
results = ddgs.text('async await site:developer.mozilla.org', max_results=5)
```

### Search and Save Results

```python
from duckduckgo_search import DDGS
import json

ddgs = DDGS()
results = ddgs.text('search query', max_results=5)

# Save to file
with open('search_results.json', 'w') as f:
    json.dump(results, f, indent=2)
```

## Error Handling

**Common issues:**

1. **Library not installed:**
   ```
   ModuleNotFoundError: No module named 'duckduckgo_search'
   Solution: pip install "duckduckgo-search>=5.0.0"
   ```

2. **No results:**
   ```
   Empty results list
   Solution: Try broader query, check spelling
   ```

3. **Network errors:**
   ```
   ConnectionError or timeout
   Solution: Check internet connection, try again
   ```

4. **Rate limiting:**
   ```
   TooManyRequestsError
   Solution: Add delays between requests, limit result count
   ```

## Best Practices

- **Respect rate limits**: Add delays between requests
- **Limit results**: Start with 5-10 results
- **Validate URLs**: Check if URLs are accessible
- **Clean content**: Remove HTML, ads, navigation
- **Cite sources**: Always include source URLs
- **Save results**: Store for later reference

## Regional Considerations

**Important Access Notes:**
- **China**: DuckDuckGo access may be unstable due to network restrictions
- **Workaround**: Consider using VPN or alternative search engines
- **Alternative**: For China-specific usage, consider Baidu or other local search engines

**Alternative search options for China:**
```python
# Baidu search (if DuckDuckGo unavailable)
import requests

def baidu_search(query):
    url = "https://www.baidu.com/s"
    params = {'wd': query}
    headers = {'User-Agent': 'Mozilla/5.0'}
    response = requests.get(url, params=params, headers=headers)
    return response.text
```

## Limitations

- Rate limits may apply
- Some sites block automated access
- Results may vary by region
- Not real-time (indexing delay)
- Cannot access paywalled content
- JavaScript-rendered content may be missed

## Integration with Other Skills

- **markitdown**: Convert web content to Markdown
- **text-analysis**: Analyze search results
- **summarization**: Summarize multiple sources

## Resources

- **GitHub**: https://github.com/deedy5/ddgs
- **PyPI**: https://pypi.org/project/duckduckgo-search/
- **License**: MIT License (free for all use)
