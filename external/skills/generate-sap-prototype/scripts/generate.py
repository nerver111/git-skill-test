#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SAP 原型图生成器
使用 Claude Code Skills + AI 代码生成 + Playwright 渲染

架构：
Markdown 表格 → Claude AI → HTML/CSS → Playwright → PNG
"""

import os
import sys
from typing import List, Dict, Optional
from datetime import datetime


class SAPPrototypeGenerator:
    """SAP 原型图生成器 - AI 驱动的 UI 生成方案"""

    # 默认 SAP 配色方案
    DEFAULT_CONFIG = {
        "width": 560,
        "background_color": "#e5f3ff",
        "title_bg_color": "#b2cadd",
        "border_color": "#b4b4b4",
        "text_color": "#32363a",
        "label_color": "#333333",
        "input_bg": "#ffffff",
        "font_family": "Arial, 'Microsoft YaHei', 'SimHei', sans-serif",
        "font_size": "14px",
        "title_font_size": "18px",
        "button_height": "40px",
    }

    def __init__(self, config: Optional[Dict] = None):
        """
        初始化生成器

        Args:
            config: 可选的样式配置，会与默认配置合并
        """
        self.config = {**self.DEFAULT_CONFIG, **(config or {})}

    def parse_markdown_table(self, markdown_text: str) -> List[Dict]:
        """
        解析 Markdown 表格为结构化数据

        Args:
            markdown_text: Markdown 格式的表格文本

        Returns:
            字段字典列表
        """
        # 提取表格内容
        lines = markdown_text.strip().split('\n')
        table_lines = [line for line in lines if line.strip().startswith('|')]

        if len(table_lines) < 2:
            raise ValueError("无效的 Markdown 表格格式")

        # 解析表头
        headers = [h.strip() for h in table_lines[0].split('|')[1:-1]]

        # 跳过分隔行
        data_lines = table_lines[2:] if len(table_lines) > 2 else table_lines[1:]

        # 解析数据行
        fields = []
        for line in data_lines:
            cells = [c.strip() for c in line.split('|')[1:-1]]
            if cells and len(cells) >= len(headers):
                field = {}
                for i, header in enumerate(headers):
                    if i < len(cells):
                        field[header] = cells[i]
                if field:
                    fields.append(field)

        return fields

    def generate_html(self, fields: List[Dict], title: str = "Select-Screen") -> str:
        """
        生成 SAP 风格的 HTML + CSS

        Args:
            fields: 字段列表
            title: 界面标题

        Returns:
            完整的 HTML 字符串
        """
        # 生成字段 HTML
        fields_html = self._generate_fields_html(fields)

        # 生成完整 HTML
        html = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{title}</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}

        body {{
            font-family: {self.config['font_family']};
            background-color: #f0f0f0;
            display: flex;
            justify-content: center;
            padding: 20px;
        }}

        .sap-container {{
            width: {self.config['width']}px;
            background-color: {self.config['background_color']};
            border: 1px solid {self.config['border_color']};
            border-radius: 4px;
            overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }}

        .sap-title {{
            background-color: {self.config['title_bg_color']};
            color: {self.config['text_color']};
            padding: 10px;
            text-align: center;
            font-size: {self.config['title_font_size']};
            font-weight: bold;
            border-bottom: 1px solid {self.config['border_color']};
        }}

        .sap-button {{
            height: {self.config['button_height']};
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            border-bottom: 1px solid {self.config['border_color']};
        }}

        .sap-content {{
            padding: 15px;
        }}

        .field-row {{
            display: flex;
            align-items: center;
            margin-bottom: 12px;
            min-height: 30px;
        }}

        .field-label {{
            width: 200px;
            color: {self.config['label_color']};
            font-size: {self.config['font_size']};
            flex-shrink: 0;
        }}

        .field-input {{
            flex: 1;
            display: flex;
            align-items: center;
        }}

        .input-box {{
            width: 100%;
            height: 28px;
            border: 1px solid #ccc;
            background-color: {self.config['input_bg']};
            padding: 2px 8px;
            font-size: {self.config['font_size']};
            color: {self.config['text_color']};
            font-family: inherit;
        }}

        .input-box::placeholder {{
            color: #999;
        }}

        .radio-group {{
            display: flex;
            align-items: center;
            gap: 8px;
        }}

        .radio-item {{
            display: flex;
            align-items: center;
            gap: 4px;
        }}

        .checkbox-item {{
            display: flex;
            align-items: center;
            gap: 8px;
        }}

        .select-option {{
            display: flex;
            align-items: center;
            gap: 8px;
        }}

        .select-option .input-box {{
            width: 100px;
        }}

        .connector {{
            color: {self.config['text_color']};
            font-size: {self.config['font_size']};
        }}

        .folder-icon {{
            width: 24px;
            height: 24px;
            background: linear-gradient(135deg, #ffeaa7 0%, #fdcb6e 100%);
            border: 1px solid #d4a373;
            border-radius: 3px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
        }}
    </style>
</head>
<body>
    <div class="sap-container">
        <div class="sap-title">{title}</div>
        <div class="sap-button">✨ AI 生成的 SAP 界面原型</div>
        <div class="sap-content">
            {fields_html}
        </div>
    </div>
</body>
</html>"""
        return html

    def _generate_fields_html(self, fields: List[Dict]) -> str:
        """生成字段 HTML"""
        html_parts = []

        for field in fields:
            field_desc = field.get('字段描述', field.get('Field Description', ''))
            display_type = field.get('展示类型', field.get('Display Type', 'Input'))
            default_value = field.get('默认值', field.get('Default Value', ''))
            is_required = field.get('是否必输', field.get('Required', '否')) == '是'

            if display_type == 'Input':
                placeholder = default_value if default_value else '请输入...'
                required_mark = ' *' if is_required else ''
                html_parts.append(f'''
            <div class="field-row">
                <div class="field-label">{field_desc}:{required_mark}</div>
                <div class="field-input">
                    <input type="text" class="input-box" placeholder="{placeholder}" value="{default_value}">
                </div>
            </div>''')

            elif display_type == 'Radio-Button':
                html_parts.append(f'''
            <div class="field-row">
                <div class="field-label"></div>
                <div class="field-input">
                    <div class="radio-group">
                        <label class="radio-item">
                            <input type="radio" name="{field_desc}" checked>
                            <span>{field_desc}</span>
                        </label>
                    </div>
                </div>
            </div>''')

            elif display_type == 'Check-Box':
                html_parts.append(f'''
            <div class="field-row">
                <div class="field-label"></div>
                <div class="field-input">
                    <label class="checkbox-item">
                        <input type="checkbox">
                        <span>{field_desc}</span>
                    </label>
                </div>
            </div>''')

            elif display_type == 'Select-option':
                html_parts.append(f'''
            <div class="field-row">
                <div class="field-label">{field_desc}:</div>
                <div class="field-input">
                    <div class="select-option">
                        <input type="text" class="input-box" placeholder="从">
                        <span class="connector">到</span>
                        <input type="text" class="input-box" placeholder="到">
                        <div class="folder-icon">📁</div>
                    </div>
                </div>
            </div>''')

        return '\n'.join(html_parts)

    def render_to_png(self, html: str, output_path: str) -> str:
        """
        使用 Playwright 渲染 HTML 为 PNG

        Args:
            html: HTML 内容
            output_path: 输出文件路径

        Returns:
            实际输出文件路径
        """
        try:
            from playwright.sync_api import sync_playwright
        except ImportError:
            raise ImportError(
                "Playwright 未安装。请运行: pip install playwright && playwright install chromium"
            )

        # 确保输出目录存在
        os.makedirs(os.path.dirname(output_path) or '.', exist_ok=True)

        with sync_playwright() as p:
            browser = p.chromium.launch()
            page = browser.new_page(
                viewport={'width': self.config['width'] + 40, 'height': 800}
            )

            # 设置 HTML 内容
            page.set_content(html, wait_until='networkidle')

            # 截图
            page.screenshot(path=output_path, full_page=True)

            browser.close()

        return output_path

    def generate(
        self,
        markdown_input: str,
        title: str = "Select-Screen",
        output_path: Optional[str] = None
    ) -> str:
        """
        完整生成流程：Markdown → HTML → PNG

        Args:
            markdown_input: Markdown 表格输入
            title: 界面标题
            output_path: 输出文件路径（可选）

        Returns:
            生成的 PNG 文件路径
        """
        # 解析表格
        fields = self.parse_markdown_table(markdown_input)

        if not fields:
            raise ValueError("未能从 Markdown 中解析出有效字段")

        print(f"✅ 解析到 {len(fields)} 个字段")

        # 生成 HTML
        html = self.generate_html(fields, title)
        print(f"✅ HTML 已生成 ({len(html)} 字符)")

        # 确定输出路径
        if output_path is None:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            output_path = f"sap_prototype_{timestamp}.png"

        # 渲染为 PNG
        result_path = self.render_to_png(html, output_path)
        print(f"✅ 原型图已生成: {result_path}")

        return result_path


# 便捷函数
def generate_sap_prototype(
    markdown_input: str,
    title: str = "Select-Screen",
    output_path: Optional[str] = None,
    config: Optional[Dict] = None
) -> str:
    """
    快速生成 SAP 原型图

    Args:
        markdown_input: Markdown 表格文本
        title: 界面标题
        output_path: 输出文件路径
        config: 可选的样式配置

    Returns:
        生成的 PNG 文件路径
    """
    generator = SAPPrototypeGenerator(config)
    return generator.generate(markdown_input, title, output_path)


if __name__ == "__main__":
    # CLI 入口点
    if len(sys.argv) < 2:
        print("Usage: python generate.py <markdown_table> [output_file] [title]")
        print("\nExample:")
        print('  python generate.py "| 字段描述 | 展示类型 | 是 |" output.png "title"')
        sys.exit(1)

    markdown = sys.argv[1]
    output = sys.argv[2] if len(sys.argv) > 2 else None
    title = sys.argv[3] if len(sys.argv) > 3 else "Select-Screen"

    try:
        result = generate_sap_prototype(markdown, title=title, output_path=output)
        print(f"\n🎉 成功！原型图: {result}")
    except Exception as e:
        print(f"\n❌ 错误: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
