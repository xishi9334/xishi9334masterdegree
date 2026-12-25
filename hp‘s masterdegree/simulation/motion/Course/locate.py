"""ASCII-only code. Select a classroom object without renaming, editing or saving."""
from pathlib import Path
import csv,json,sys
import pythoncom
import win32com.client as com

root=Path(__file__).resolve().parent
catalog=json.loads((root/'catalog.json').read_text('ascii'))
with (root/'objects.csv').open(encoding='utf-8-sig') as f:
    lookup={(row['lesson'],row['id']):row for row in csv.DictReader(f)}

def focus(app,lesson,code):
    if not (1<=lesson<=len(catalog)):
        raise ValueError("Choose a lesson from 1 to 5.")
    tag,rel,case=catalog[lesson-1]
    target=(root/rel).resolve(strict=True)
    if not target.is_relative_to((root.parent/'Models').resolve()) or target.suffix!='.CATAnalysis':
        raise ValueError("Unexpected file")
    doc=next((d for d in app.Documents if d.FullName==str(target)),None)
    if doc is None:
        raise ValueError("Please open this teaching copy in Motion first: "+str(target))
    row=lookup.get((tag,code.upper()))
    if not row:
        raise ValueError("Unknown ID for this lesson.")
    doc.Activate()
    if app.ActiveDocument.FullName!=str(target):
        raise RuntimeError("Unexpected document")
    model=doc.Analysis.AnalysisModels.Item(1)
    group=next(g for g in model.AnalysisSets if g.Name==row['group'])
    objects=list(group.AnalysisEntities)
    i=int(row['id'][1:])-1
    if i>=len(objects) or objects[i].Name!=row['object']:
        raise RuntimeError("Tree changed. Match by group and name manually.")
    print(row['group'],row['object'],row['reading'])
    if sum(e.Name==objects[i].Name for e in objects)>1:
        print("Repeated name. Verify attachment points.")
    selection=doc.Selection
    selection.Clear()
    selection.Add(objects[i])
    print("Selection count:",selection.Count)

def main():
    app=com.Dispatch(pythoncom.GetActiveObject("{87FD6F40-E252-11D5-8040-0010B5FA1031}").QueryInterface(pythoncom.IID_IDispatch))
    if "Virtual.Lab 13.3" not in app.Caption:raise RuntimeError("Virtual.Lab 13.3 expected")
    if len(sys.argv)>1:
        focus(app,int(sys.argv[1]),sys.argv[2])
        return
    print("1 Hook | 2 Nose gear | 3 Main gear | 4 Cable | 5 Total")
    while True:
        try:
            s=input("Lesson and ID, e.g. 1 B002 (Enter to quit): ").strip()
            if not s:break
            n,key=s.split()
            focus(app,int(n),key)
        except EOFError:break
        except Exception as ex:print("Check active copy:",ex)
if __name__=="__main__":main()

