import docx
from docx.document import Document
from docx.oxml.ns import qn

def iter_block_items(parent):
    """Yield paragraphs and tables in document order."""
    body = parent.element.body
    for child in body:
        if child.tag == qn('w:p'):
            yield ('paragraph', docx.text.paragraph.Paragraph(child, parent))
        elif child.tag == qn('w:tbl'):
            yield ('table', docx.table.Table(child, parent))

def table_to_text(table):
    lines = []
    for row in table.rows:
        cells = [cell.text.replace('\n', ' | ') for cell in row.cells]
        lines.append(' ||| '.join(cells))
    return '\n'.join(lines)

doc = docx.Document(r'c:\Users\User\StudioProjects\ncm26\Cricket_Manager_Complete_Guide_v3.docx')

with open(r'c:\Users\User\StudioProjects\ncm26\docx_full_dump.txt', 'w', encoding='utf-8') as f:
    for btype, block in iter_block_items(doc):
        if btype == 'paragraph':
            style = block.style.name if block.style else 'None'
            text = block.text
            if style and 'Heading' in str(style):
                f.write(f'\n=== [{style}] {text} ===\n\n')
            elif style == 'List Paragraph':
                f.write(f'  - {text}\n')
            else:
                if text.strip():
                    f.write(f'{text}\n')
        elif btype == 'table':
            f.write('\n[TABLE START]\n')
            for row in table.rows if False else block.rows:
                cells = []
                for cell in row.cells:
                    cells.append(cell.text.strip().replace('\n', '\n    '))
                f.write(' | '.join(cells) + '\n')
            f.write('[TABLE END]\n\n')

print("Done. Written to docx_full_dump.txt")
