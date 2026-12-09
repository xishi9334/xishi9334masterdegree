"""Check document links, generated data, diagrams and final hardware assumptions."""
from pathlib import Path
import json
import re
import xml.etree.ElementTree as ET

root=Path(__file__).resolve().parent
docs=list(root.rglob('*.md'))
links=[(p,x) for p in docs for x in re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf-8'))
       if not x.startswith(('http','codex:','#'))]
broken=[f'{p.relative_to(root)}: {x}' for p,x in links if not (p.parent/x).exists()]
assert not broken,broken
data=json.loads((root/'计算核查结果.json').read_text(encoding='utf-8'))
assert data['confirmed_hardware']['approx_stop_distance_m']==[30,40]
assert data['confirmed_hardware']['brake_rated_torque_Nm'] is None
assert data['confirmed_hardware']['current_full_scale_A'] is None
for p in root.glob('*.svg'):
    ET.parse(p)
assert len(list(root.glob('*.svg')))==3
assert len(list(root.glob('*.png')))==3
assert len(list(root.glob('附录_接口规格/plant-models/existing_arresting_rig/*.md')))==4
assert len(list(root.glob('附录_接口规格/algorithms/retrofit_dual_tension_control/*.md')))==4
assert data['algebraic_checks']['geometric_work_balance']=='passed'
print(json.dumps({'markdown_files':len(docs),'local_links':len(links),'broken_links':broken,
                  'svg_count':3,'png_count':3,'hardware_assumptions':'confirmed values retained; current and torque ratings unknown',
                  'checks':'passed','scope':'document and calculation checks only; no hardware tests or new Simulink run'},
                 ensure_ascii=False,indent=2))
