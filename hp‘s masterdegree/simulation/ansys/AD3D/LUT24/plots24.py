from pathlib import Path
import json,csv
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
mpl.rcParams.update({'font.family':'Microsoft YaHei','axes.unicode_minus':False,'axes.edgecolor':'#a6bdbd','text.color':'#113c4c','axes.labelcolor':'#113c4c'})
root=Path(__file__).parent/'map'
t=json.loads((root/'table.json').read_text())
x,y=np.meshgrid(t['rpm'],t['branch_A'])
fig=plt.figure(figsize=(13,8),layout='constrained')
for k,g in enumerate(t['gap_mm']):
    ax=fig.add_subplot(2,2,k+1,projection='3d')
    z=np.array(t['Nm'][k])
    ax.plot_surface(x,y,z,cmap='viridis',vmin=0,vmax=900,edgecolor='#20435a',linewidth=.5,alpha=.87)
    ax.scatter(x,y,z,c='#0d3243',s=8)
    ax.set(xlabel='转速 (rpm)',ylabel='支路电流 (A)',zlabel='转矩 (N·m)',zlim=(0,950),yticks=t['branch_A'],xticks=t['rpm'])
    ax.view_init(24,-57);ax.set_title(f'单侧气隙 {g:.2f} mm')
ax=fig.add_subplot(223)
for i,color in enumerate(['#21679c','#008573','#d47131'],1):
    for j,g in enumerate(t['gap_mm']):
        ax.plot(t['rpm'],t['Nm'][j][i],marker='o',ls=['-','--'][j],color=color,label=f"{t['branch_A'][i]} A / {g:.2f} mm")
ax.set(xlabel='转速 (rpm)',ylabel='平均制动转矩 (N·m)',xticks=t['rpm'],title='恒流节点与线性插值');ax.grid(alpha=.22);ax.legend(ncol=2,fontsize=8,loc='upper left')
ax=fig.add_subplot(224)
rows=list(csv.DictReader((root/'voltage_trace.csv').open(encoding='utf-8-sig')))
ax.plot([float(r['ms']) for r in rows],[float(r['total_A']) for r in rows],color='#0b756b')
ax.axhline(96,color='#c05d25',ls='--',label='冷态电阻估计 96 A')
ax.set(xlabel='时间 (ms)',ylabel='总电流 (A)',title='24 V 预励磁直供试验  ·  1500 rpm / 0.85 mm');ax.legend();ax.grid(alpha=.22)
fig.suptitle('双盘电涡流制动器   /   Maxwell 3D 表面加密 D 模型',fontsize=17)
fig.savefig(root/'results.png',dpi=155)
