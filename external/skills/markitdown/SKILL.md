---
name: markitdown
description: Convert various document formats to Markdown using Microsoft's MarkItDown library. Supports PDF, PowerPoint, Word, Excel, images, audio, and HTML.
isolated-context: false
allowed-tools: execute, bash, read_file, write_file
---

# MarkItDown - Document to Markdown Converter

## Overview

This skill provides document conversion capabilities using Microsoft's open-source MarkItDown library, which converts 20+ document formats to clean Markdown.

## When to Use

Use this skill when:
- Converting PDF documents to Markdown
- Converting PowerPoint presentations to Markdown
- Converting Word documents to Markdown
- Converting Excel spreadsheets to Markdown
- Extracting text from images (OCR)
- Extracting text from audio files
- Converting HTML to Markdown
- Processing document attachments for analysis

## Installation

MarkItDown should be installed as a project dependency. If not available:

```bash
pip install "markitdown[pptx]"
```

## Workflow

1. **Identify input file** - Get the file path to convert
2. **Convert to Markdown** - Use `python -m markitdown`
3. **Process output** - Read or save the Markdown
4. **Handle errors** - Check for conversion issues

## Usage

### Basic Conversion

```bash
# Convert file to markdown (stdout)
python -m markitdown document.docx

# Convert and save to file
python -m markitdown document.pptx > output.md

# Convert multiple files
python -m markitdown *.pdf > all-docs.md
```

### Supported Formats

**Documents:**
- PDF (.pdf)
- PowerPoint (.pptx, .ppt)
- Word (.docx, .doc)
- Excel (.xlsx, .xls)
- HTML (.html, .htm)
- Text (.txt, .md, .csv)

**Media:**
- Images (.png, .jpg, .jpeg, .gif, .bmp, .tiff) - with OCR
- Audio (.wav, .mp3, .ogg, .flac) - with transcription

**Archives:**
- ZIP (.zip) - extracts and converts contents

## Common Scenarios

### Convert PDF to Markdown

```bash
python -m markitdown report.pdf > report.md
```

### Convert PowerPoint Presentation

```bash
python -m markitdown presentation.pptx > presentation.md
```

### Extract Text from Image (OCR)

```bash
python -m markitdown screenshot.png > extracted_text.md
```

### Batch Convert Multiple Files

```bash
mkdir -p converted
for file in *.pdf; do
    python -m markitdown "$file" > "converted/${file%.pdf}.md"
done
```

### Convert and Save to Artifact

```bash
# Convert and save for further processing
python -m markitdown document.docx > /artifacts/document.md
```

## Output Format

MarkItDown produces clean Markdown with:
- Proper heading hierarchy
- Table formatting
- List preservation
- Code blocks
- Image references
- Metadata preservation

## Error Handling

**Common issues:**

1. **Missing library:**
   ```bash
   Error: No module named markitdown
   Solution: pip install "markitdown[pptx]"
   ```

2. **Unsupported format:**
   ```
   Error: Unsupported file format
   Solution: Check file extension is in supported formats list
   ```

3. **Corrupted file:**
   ```
   Error: Cannot read file
   Solution: Verify file is not corrupted
   ```

## Best Practices

- **Batch processing**: Process multiple files using shell loops
- **Output organization**: Create dedicated output directories
- **File naming**: Preserve original filename with .md extension
- **Quality check**: Review output for formatting issues
- **Large files**: Process large documents separately

## Integration with Other Skills

- **docx/pdf/pptx/xlsx**: Use MarkItDown for quick text extraction
- **text-analysis**: Analyze converted document content
- **data-extraction**: Extract structured data from documents
- **summarization**: Summarize long documents

## Resources

- **GitHub**: https://github.com/microsoft/markitdown
- **PyPI**: https://pypi.org/project/markitdown/
