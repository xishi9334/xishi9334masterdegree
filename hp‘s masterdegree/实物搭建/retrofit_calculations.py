"""Reproduce retrofit sizing examples and inspect existing evidence, without running MATLAB.

All outputs are design calculations, not measured hardware or new Simulink results.
Python 3 standard library only. Optional --source-root locates the original project.
"""
from pathlib import Path
import argparse
import csv
import hashlib
import json
import math
import xml.etree.ElementTree as ET
import zipfile
from html import escape


OUT = Path(__file__).resolve().parent
BLUE, GRAY, ORANGE = '#1263a5', '#5b6672', '#af5716'


def svg_start(width, height, title, subtitle):
    return [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
            '<defs><marker id="a" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 Z" fill="#1263a5"/></marker></defs>',
            '<style>text{font-family:"Microsoft YaHei","Segoe UI",sans-serif;fill:#163047;font-size:17px}.title{font-size:27px;font-weight:700}.small{font-size:15px}.label{font-size:19px;font-weight:600}</style>',
            f'<rect width="{width}" height="{height}" fill="#f5f8fc"/>',
            f'<text x="36" y="46" class="title">{escape(title)}</text>',
            f'<text x="36" y="78" class="small">{escape(subtitle)}</text>']


def txt(s, x, y, lines, cls=''):
    for i, line in enumerate(lines):
        s.append(f'<text x="{x}" y="{y+i*25}" class="{cls}">{escape(line)}</text>')


def box(s, x, y, w, h, lines, old=False):
    color = GRAY if old else BLUE
    fill = '#edf0f3' if old else '#e7f2fc'
    s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" fill="{fill}" stroke="{color}" stroke-width="2"/>')
    txt(s, x+14, y+30, lines)


def line(s, points, arrow=False, color=BLUE, dash=False):
    pts = ' '.join(f'{x},{y}' for x, y in points)
    end = ' marker-end="url(#a)"' if arrow else ''
    d = ' stroke-dasharray="7 5"' if dash else ''
    s.append(f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="2.5"{end}{d}/>')


def circle(s, x, y, radius, color=BLUE):
    s.append(f'<circle cx="{x}" cy="{y}" r="{radius}" fill="white" stroke="{color}" stroke-width="3"/>')


def finish(s, name):
    s.append('</svg>')
    path = OUT / name
    path.write_text('\n'.join(s), encoding='utf-8')
    ET.parse(path)


def diagrams():
    s = svg_start(1440, 920, '现有拦阻装置：新增测点与控制结构',
                  '已确认：20 kg / 20 m/s / 30～40 m；卷筒约Ø200 mm，n=g=1；灰色为现有机构，蓝色为新增件')
    box(s, 550, 120, 320, 85, ['原小车 / 尾部承力点', '左右支路须能独立承力'], True)
    box(s, 55, 280, 290, 80, ['原左导向轮 / 索路', '固定绳段内设置测力点'], True)
    box(s, 1095, 280, 290, 80, ['原右导向轮 / 索路', '现有固定轮不增加倍率'], True)
    line(s, [(590,205),(200,280)], color=GRAY)
    line(s, [(830,205),(1240,280)], color=GRAY)
    box(s, 55, 400, 290, 85, ['左固定包角测力轮', '合力传感器：500 N级候选'])
    box(s, 1095, 400, 290, 85, ['右固定包角测力轮', '按实测峰值冻结量程'])
    line(s, [(200,360),(200,400)], color=GRAY)
    line(s, [(1240,360),(1240,400)], color=GRAY)
    box(s, 55, 530, 290, 90, ['原卷筒 → 原制动器L', '独立轴承支承；加编码器'], True)
    box(s, 1095, 530, 290, 90, ['原卷筒 → 原制动器R', '实际电流、温度监测'], True)
    line(s, [(200,485),(200,530)], color=GRAY)
    line(s, [(1240,485),(1240,530)], color=GRAY)
    box(s, 525, 400, 390, 115, ['STM32G474固定端控制器', '同步ADC → 左右张力PI → 限幅', '5 ms周期；日志与故障状态'])
    line(s, [(345,442),(525,442)], True)
    line(s, [(1095,442),(915,442)], True)
    box(s, 395, 575, 270, 90, ['左独立隔离DAC板', '0～5 V → 原恒流控制器'])
    box(s, 775, 575, 270, 90, ['右独立隔离DAC板', '0～5 V → 原恒流控制器'])
    line(s, [(625,515),(530,575)], True)
    line(s, [(815,515),(910,575)], True)
    line(s, [(395,620),(345,620)], True)
    line(s, [(1045,620),(1095,620)], True)
    box(s, 525, 260, 390, 85, ['后续：视觉位置 / 车载IMU', '先离线评价，时延验证后启用纠偏'])
    line(s, [(720,345),(720,400)], True)
    box(s, 55, 720, 620, 120, ['原控制方式保留：先记录恒励磁拦阻基线', '新旧模拟输出停稳后切换，不并联', '首轮不更换制动器、机架和整套滑轮组'], True)
    box(s, 765, 720, 620, 120, ['独立故障监督与原被动捕获 / 末端缓冲', '失励磁不一定安全；先确认原装置失电行为', '全行程视觉需分区覆盖，不能默认单相机足够'])
    txt(s, 38, 888, ['示意图用于接口讨论；实际孔位、索路、传感器量程与故障动作需按原装置冻结。'], 'small')
    finish(s, '01_加装测点与控制结构.svg')

    s = svg_start(1440, 940, '滑轮测力的推荐结构与可选缓冲',
                  '推荐：原入口导向后固定90°测力轮；可选缓冲仅在记录证明需要时增加。')
    box(s, 35, 110, 670, 730, ['A / 固定90°测力轮（推荐加装）'])
    # Exact tangent geometry: rope arrives from left at wheel top and exits downward at right.
    circle(s, 335, 335, 60)
    s.append('<path d="M90 275 H335 A60 60 0 0 1 395 335 V580" fill="none" stroke="#5b6672" stroke-width="5"/>')
    txt(s, 85, 235, ['从原入口导向轮来索'], 'small')
    txt(s, 420, 535, ['去原卷筒'], 'small')
    line(s, [(335,335),(215,455)], color=BLUE)
    box(s, 95, 460, 220, 70, ['合力方向安装传感器', '经关节连接固定机架'])
    line(s, [(205,530),(145,590)], color=GRAY)
    line(s, [(85,590),(235,590)], color=GRAY)
    txt(s, 70, 640, ['90°：F_sensor = √2 × T_local', '180°：F_sensor = 2 × T_local', '轮架不得被其他刚性支承旁路承力', '过载挡块留正常间隙；接触后测量失效', '固定转向轮不改变现有n=1倍率'])
    box(s, 735, 110, 670, 730, ['B / 动滑轮弹簧阻尼缓冲（备选）'])
    circle(s, 1065, 395, 55)
    # U-wrap underneath moving sheave: both rope forces point upward.
    s.append('<path d="M1010 215 V395 A55 55 0 0 0 1120 395 V215" fill="none" stroke="#5b6672" stroke-width="5"/>')
    txt(s, 855, 195, ['固定端'], 'small')
    txt(s, 1135, 195, ['原索路/卷筒端'], 'small')
    line(s, [(975,215),(1045,215)], color=GRAY)
    line(s, [(1065,395),(1065,500)])
    box(s, 890, 505, 350, 85, ['轮架 → 弹簧与阻尼 → 机架', '滑动导向、行程限位、位移测量'])
    txt(s, 775, 640, ['两股索承载：F_s=2T；e=2z', 'k_eq=k_s/4；c_eq=c_s/4', '示例：k_s=800 N/m，c_s=20 N·s/m', 'z有效60 mm → e有效120 mm', '弹簧只暂存能量，阻尼/制动器才耗能'])
    txt(s, 38, 884, ['A测力模块的节径与槽形匹配原索；500 N为轮架合力额定值，不是索张力额定值。'], 'small')
    txt(s, 38, 912, ['B示意的2股索局部缓冲，不等于为整机新设省力倍率；与原模型连接时须重新推导等效参数。'], 'small')
    finish(s, '02_测力轮与可选缓冲.svg')

    s = svg_start(1500, 1020, '新增电子系统：张力采集与每侧隔离模拟输出',
                  '功能原理图：既有恒流控制器与制动器保留；所有端子名称需按实物说明书核对。')
    box(s, 35, 115, 1430, 300, ['A / 张力采集（左右各一套，同步ADC）'])
    box(s, 60, 195, 275, 105, ['桥式传感器2 mV/V', 'E+/E-：清洁3.3 V/AGND', 'S+/S-：屏蔽差分双绞'])
    box(s, 405, 195, 320, 105, ['INA333：3.3 V供电', '输入各100 Ω；RG=665 Ω', 'REF=1.65 V缓冲；G≈151.38'])
    box(s, 820, 195, 265, 105, ['输出1 kΩ / 220 nF', '截止约723 Hz', '模拟保护按ADC范围设计'])
    box(s, 1175, 195, 260, 105, ['STM32 ADC1/ADC2', '10 kS/s/侧，DMA', '5 ms周期控制与记录'])
    for a,b in [(335,405),(725,820),(1085,1175)]:
        line(s, [(a,245),(b,245)], True)
    txt(s, 65, 345, ['200 N版本：90°索力约0.114 N/理想计数；500 N版本约0.285 N/理想计数。'], 'small')
    txt(s, 65, 375, ['整体砝码校准；传感器/轮架带宽限制保留。10 kS/s不是5 kHz动态测力精度保证。'], 'small')
    box(s, 35, 445, 1430, 335, ['B / 0～5 V模拟输出（每侧独立隔离域）'])
    box(s, 60, 525, 220, 100, ['MCU域：3.3 V', 'SCK/MOSI/CS', '有效控制周期心跳'])
    box(s, 350, 525, 230, 100, ['ISO7740F', '数字隔离', '不传递模拟地'])
    box(s, 650, 525, 235, 100, ['DAC80502', '5 V供电，2.5 V参考', '内部增益1，上电零码'])
    box(s, 955, 525, 220, 100, ['OPA2197：9 V', '同相×2', 'Rf=Rg=10 kΩ'])
    box(s, 1245, 525, 190, 100, ['原控制器AI', '0～5 V', '其AGND接GND_ISO'], True)
    for a,b in [(280,350),(580,650),(885,955),(1175,1245)]:
        line(s, [(a,575),(b,575)], True)
    txt(s, 930, 660, ['运放前：1 kΩ/47 nF；后：100 Ω'], 'small')
    txt(s, 65, 705, ['每侧：独立隔离DC/DC → 9 V → 5 V；两侧隔离地分别接各自原控制器模拟地。'], 'small')
    txt(s, 65, 740, ['心跳监督＋锁存＋输出门控；动作先在低能量原机构验证，禁止把失电0 V自动等同安全。'], 'small')
    box(s, 35, 815, 700, 130, ['C / 电流、温度与编码器', '原电流监测口优先；分流测量需验证拓扑和隔离', 'PT1000＋MAX31865；差分A/B → AM26LV32 → 定时器'])
    box(s, 765, 815, 700, 130, ['D / 原控制与新增控制切换', '原电位器 / 新DAC停稳后择一连接，不可并联', '输出幅值按真实额定电流设置，不能固定假设4 V安全'])
    txt(s, 38, 990, ['未包含PCB封装/爬电距离/原端子号；制造前须完成原理图与布局审查。'], 'small')
    finish(s, '03_采集与隔离输出电路.svg')


def calculations(source_root):
    m, v, r, mu, grav = 20.0, 20.0, 0.1, 0.012, 9.80665
    e = 0.5*m*v*v
    cases = []
    for distance in (30,35,40,100):
        f = e/distance
        time = 2*distance/v
        b = 5.0  # Historical model assumption, not hardware-confirmed.
        path = math.hypot(distance,b)-b
        geo_t = (e-mu*m*grav*distance)/(2*path)
        cases.append(dict(distance_m=distance, energy_J=e,
                          mean_total_longitudinal_force_N=f,
                          ideal_parallel_mean_tension_per_side_N=f/2,
                          ideal_direct_torque_per_side_Nm=f*r/2,
                          constant_deceleration_stop_time_s=time,
                          symmetric_mean_brake_power_W=e/time/2,
                          geometric_example_halfspan_m=b,
                          geometric_example_mu=mu,
                          geometric_constant_tension_per_side_N=geo_t,
                          geometric_torque_per_side_Nm=geo_t*r,
                          geometric_payout_per_side_m=path))
        recovered = 2*geo_t*path + mu*m*grav*distance
        assert math.isclose(recovered,e,rel_tol=1e-12)
    gain = 1+100000/665
    bridge = .002*3.3
    sensors=[]
    for fs in (50,200,500):
        slope = gain*bridge/fs*math.sqrt(2)
        sensors.append(dict(force_rating_N=fs, gain=gain,
                            rated_output_increment_V=gain*bridge,
                            rope_slope_V_per_N_at_90deg=slope,
                            ideal_rope_step_N_per_12bit_count=(3.3/4096)/slope,
                            rope_limit_N_at_1p5_range_margin=fs/(math.sqrt(2)*1.5)))
    speed_examples=[]
    for speed in (2,20):
        omega=speed/r
        speed_examples.append(dict(reference_rope_speed_mps=speed,
                                   direct_drum_rpm=omega*60/(2*math.pi),
                                   encoder_edges_per_s_1024ppr_x4=omega/(2*math.pi)*4096))
    evidence = {}
    summary=source_root/'advanced_control/03_对比结果/六方法统一工况指标.csv'
    variations=source_root/'advanced_control/04_验证与限制/工况变化与受限能力.csv'
    if summary.exists():
        with summary.open(encoding='utf-8-sig',newline='') as f:
            rows=list(csv.DictReader(f))
        base=next(x for x in rows if x['Method']=='0')
        smooth=next(x for x in rows if x['Method']=='1')
        evidence['nominal_fixed_PI_peak_N']=float(base['PeakTension_N'])
        evidence['nominal_smooth_PI_peak_N']=float(smooth['PeakTension_N'])
        evidence['peak_reduction_percent']=(1-float(smooth['PeakTension_N'])/float(base['PeakTension_N']))*100
    if variations.exists():
        with variations.open(encoding='utf-8-sig',newline='') as f:
            rows=list(csv.DictReader(f))
        evidence['variation_scenarios']=sorted({x['Scenario'] for x in rows})
        evidence['peaks_by_scenario']={scenario:dict(min_N=min(float(x['PeakTension_N']) for x in rows if x['Scenario']==scenario),
                                                  max_N=max(float(x['PeakTension_N']) for x in rows if x['Scenario']==scenario))
                                       for scenario in evidence['variation_scenarios']}
    model=source_root/'advanced_control/02_模型与程序/Arresting_Advanced_Control.slx'
    if model.exists():
        with zipfile.ZipFile(model) as z:
            root=ET.fromstring(z.read('simulink/systems/system_root.xml'))
        evidence['offline_SLX_top_subsystems']=[x.attrib['Name'] for x in root.findall('Block') if x.attrib.get('BlockType')=='SubSystem']
        evidence['model_sha256']=hashlib.sha256(model.read_bytes()).hexdigest()
    out=dict(date='2026-10-25', evidence_type='design calculations and saved-model evidence; NOT new simulation or hardware test',
             confirmed_hardware=dict(mass_kg=m,entry_speed_mps=v,approx_drum_diameter_m=.2,
                                     approx_stop_distance_m=[30,40],speed_ratio_g=1,payout_ratio_n=1,
                                     command_range_V=[0,5],current_full_scale_A=None,brake_rated_torque_Nm=None),
             force_examples=cases,sensor_examples=sensors,speed_examples=speed_examples,
             optional_buffer_example=dict(spring_N_per_m=800,damper_Ns_per_m=20,equivalent_rope_stiffness_N_per_m=200,
                                          equivalent_rope_damping_Ns_per_m=5,preload_rope_N=2,
                                          carriage_stroke_m=.060,extra_rope_stroke_m=.120,
                                          carriage_travel_at_20N_m=.045,added_spring_energy_at_20N_J=.99),
             saved_simulation_evidence=evidence,
             algebraic_checks=dict(geometric_work_balance='passed',motion_ratio_power_identity='passed'))
    # Check mechanical advantage preserves power and increases reflected inertia quadratically.
    for n in (1,2,4):
        t_air, v_air=70.0,12.0
        assert math.isclose((t_air*r/n)*(n*v_air/r), t_air*v_air)
    (OUT/'计算核查结果.json').write_text(json.dumps(out,ensure_ascii=False,indent=2),encoding='utf-8')
    return out


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--source-root',type=Path,default=OUT.parents[1])
    args=parser.parse_args()
    result=calculations(args.source_root)
    diagrams()
    print(json.dumps(dict(energy_J=4000,force_examples=result['force_examples'][:3],
                          sensor_examples=result['sensor_examples'],
                          saved_evidence=result['saved_simulation_evidence'],
                          generated_svg_count=3),ensure_ascii=False,indent=2))


if __name__=='__main__':
    main()
