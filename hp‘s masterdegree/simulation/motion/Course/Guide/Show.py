from pathlib import Path
import sys,pythoncom,win32com.client as com
root=Path(__file__).resolve().parents[2]
target=root/'Models/analysis1/Yasuo_Analysis1.CATAnalysis'
try:
    app=com.Dispatch(pythoncom.GetActiveObject("{87FD6F40-E252-11D5-8040-0010B5FA1031}").QueryInterface(pythoncom.IID_IDispatch))
    if 'Virtual.Lab 13.3' not in app.Caption:raise ValueError('Start LMS Virtual.Lab 13.3 first.')
    doc=next((x for x in app.Documents if Path(x.FullName)==target),None)
    if doc is None:
        if app.Documents.Count:raise ValueError('Close other documents first. Save your own changes.')
        doc=app.Documents.Open(str(target))
    doc.Activate()
    if Path(app.ActiveDocument.FullName)!=target:raise ValueError('Unexpected active model')
    app.RefreshDisplay=True
    v=app.ActiveWindow.ActiveViewer
    v.Reframe()
    name=sys.argv[1]
    if name!='Fit':
        y,z,count={'Aircraft':(-4350.,1100.,10),'Hook':(-4650.,760.,13),'Gear':(-2850.,650.,11)}[name]
        vp=v.Viewpoint3D
        vp.PutSightDirection((-1.,0.,0.));vp.PutUpDirection((0.,0.,1.))
        vp.PutOrigin((20000.,y,z))
        v.Viewpoint3D=vp
        for i in range(count):v.ZoomIn()
    v.Update()
    print('View:',name)
except Exception as ex:
    print('Open LMS Virtual.Lab 13.3 first. Check the active model.',ex)
    sys.exit(1)
