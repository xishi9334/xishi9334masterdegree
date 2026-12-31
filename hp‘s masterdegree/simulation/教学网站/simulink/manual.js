const extra={}
for(let line of `FramePeriod 帧周期 按帧处理时相邻数据帧的时间间隔
DisplayFullPath 完整路径 在标题中显示模块所在层级
FrameBasedProcessingString 帧处理 决定输入元素按独立通道还是连续采样解释
MaximizeAxes 最大化坐标区 扩展绘图区域
AxesScalingNumUpdates 缩放更新次数 指定按更新次数缩放时的间隔
TimeSpanOverrunAction 时间窗溢出处理 决定波形超出显示范围后卷绕或滚动
TimeDisplayOffset 时间显示偏移 平移显示时间原点
TimeAxisLabels 时间刻度标签 选择显示时间刻度的子图
ShowTimeAxisLabel 时间轴标题 切换横轴标题显示
ActiveDisplayString 活动显示区 选择本次外观设置作用的子图
Title 标题 填显示区标题或信号标签占位符
PlotAsMagnitudePhase 幅相图 将复数曲线显示为幅值和相位
YLabel 纵轴标题 填通道量和单位
DataLoggingLimitDataPoints 限制记录点数 只保存末尾指定数量的点
DataLoggingMaxPoints 最大记录点数 限制开启后有效
DataLoggingDecimateData 抽取记录 开启后跳过中间部分采样
DataLoggingDecimation 抽取倍数 每隔指定数量的点保存一次
BlockChoice 模块选择 指定可配置子系统的活动实现
TemplateBlock 模板块 指向可配置实现的模板
MemberBlocks 成员块 列出可供选择的实现
ShowSubsystemReinitializePorts 重新初始化端口 显示用于重新初始化的接口
MinAlgLoopOccurrences 减少代数环 尝试减少原子执行边界引入的人工代数环
ScheduleAs 调度方式 选择系统作为独立任务或按模型安排执行
PartitionName 分区名 指定调度所属分区
SystemSampleTime 系统采样时间 配置执行单元更新周期
SetExecutionDomain 指定执行域 开启后可手动设置执行域
ExecutionDomainType 执行域类型 选择连续或离散等时间域
RTWFcnNameOpts 函数命名方式 选择自动或指定生成函数名
RTWFcnName 函数名 自定义生成代码中的函数名称
RTWFileNameOpts 文件命名方式 选择生成文件名来源
RTWFileName 文件名 设置生成文件名称
FunctionInterfaceSpec 函数接口 定义生成函数的参数接口
FunctionWithSeparateData 数据分离 控制生成函数的数据组织方式
RTWMemSecFuncInitTerm 初始化与终止代码段 选择对应函数存储段
RTWMemSecFuncExecute 执行代码段 选择运行函数存储段
RTWMemSecDataConstants 常量存储段 设置常量放置位置
RTWMemSecDataInternal 内部数据段 设置内部状态数据位置
RTWMemSecDataParameters 参数数据段 设置参数在目标代码中的存储位置
IsSubsystemVirtual 虚拟子系统 标识当前是否仅作模型层次组织
Variant 变体 开启多套可选实现
VariantChoicesSpecifier 变体选项定义 指定候选实现的来源
VariantChoicesEnumeration 变体枚举 用枚举类型表达可选实现
VariantControlVariable 变体控制变量 指定决定激活分支的变量
VariantControlMode 变体控制模式 选择标签或表达式等控制方式
VariantControl 变体条件 决定当前候选实现的激活条件
LabelModeActiveChoice 活动标签 选择标签模式下启用的实现
VariantActivationTime 变体激活时机 决定何时解析选择条件
EmptyChoice 空选择 控制无实现激活时的行为
PassThrough 直通 在适用条件下允许输入直连输出
PropagateVariantConditions 传播变体条件 将有效条件传播到相连模块
AllowFlexibleInterface 灵活接口 允许不同候选实现存在接口差异
Latency 延迟 设置适用执行方式下的延迟量
AutoFrameSizeCalculation 自动计算帧长 根据模型帧处理配置推断帧大小
BusOutputAsStruct 结构体总线 将总线按非虚拟结构组织
BusVirtuality 总线虚拟性 选择虚拟或非虚拟总线表达
Interpolate 内插 外部数据时间点之间插值
InputConnect 输入连接 指定外部输入的连接设置
DataMode 数据模式 选择信号或消息接口
MessageQueueUseDefaultAttributes 默认队列属性 采用系统规定的消息队列配置
MessageQueueCapacity 队列容量 可等待处理的消息数量
MessageQueueType 队列类型 规定消息取出顺序
MessageQueueOverwriting 队列覆盖 队列已满时是否覆盖消息
SignalName 信号名称 标识输出信号
StorageClass 存储类 控制生成代码中的变量声明方式
EnsureOutportIsVirtual 确保虚拟输出 要求端口不引入额外执行语义
MustResolveToSignalObject 解析为信号对象 要求找到同名信号对象
OutputWhenUnConnected 未连接时输出 选择未连接时的处理策略
OutputWhenUnconnectedValue 未连接输出值 指定缺少输入时的默认值
VectorParamsAs1DForOutWhenUnconnected 默认值维度 将未连接输出的向量值视为一维
SignedPower 带符号幂 对绝对值取幂再恢复符号
AlgorithmType 算法类型 选择数值求解实现
Iterations 迭代次数 控制迭代近似的计算量
StateStorageClass 状态存储类 控制生成代码中状态变量的存储
RTWStateStorageTypeQualifier 状态类型限定符 给生成的状态声明添加限定属性
LookupTableObject 查表对象 集中保存断点、表值和类型
ApplyFullPrecisionForLinearInterpolation 全精度内插 使用较高精度计算线性内插中间量
SupportTunableSize 可调尺寸 允许在支持的配置中改变有效尺寸`.split('\n')){let [k,l,w]=line.split(' ');extra[k]=[l,w]}
for(let i=1;i<=30;i++){for(let [k,l,w] of [['','取值','指定递增节点'],['FirstPoint','首点','均匀网格起点'],['Spacing','间距','均匀网格步长'],['Min','最小值','预期下界'],['Max','最大值','预期上界'],['DataTypeStr','数据类型','节点的存储精度']])extra['BreakpointsForDimension'+i+k]=['轴 '+i+' '+l,w];extra['N'+i]=['轴 '+i+' 点数','该方向的断点数量']}
extra.MaximumIndicesForEachDimension=['各维最大索引','限制可调网格各轴可用索引']


const manual={
Constant:"常量｜双击后填常数或 P 字段，接到需要固定输入的位置。先在左侧电流框读出表达式，再去右侧比较。两边取同一字段时改一次参数会同时影响两侧。",
Gain:"增益｜上游信号乘以增益。先写清输入和输出单位，再判断用乘法还是倒数。卷筒半径 0.1 m 时，1 N·m 在理想传动下对应 10 N。",
Sum:"求和｜从上往下核对每个端口的正负号。目标值减测量值用 +-。输入 10 和 8 时应得到 2，若变成 18 就检查符号列表。",
Product:"乘除｜按输入顺序写 ** 或 */。把运动判定乘到制动力上，判定为 0 时输出应归零。做除法前先检查分母接近零的工况。",
Integrator:"连续积分｜把加速度接到输入，输出为速度，再串一个积分器得到位置。首点由初始条件决定。试算初速 20、加速度 −2，1 秒后应为 18 m/s。",
DiscreteIntegrator:"离散积分｜把误差按采样周期累积。前向欧拉每拍增加 K×Ts×u。误差持续为正时，对照饱和上限检查积分是否还在增长。",
'Compare To Constant':"与常数比较｜输入速度，选 >，常数填 0。依次代入 −1、0、1，应得到假、假、真。若改成 ≥，停车瞬间的判断会改变。",
Scope:"示波器｜双击打开波形窗口。运行后先自动缩放，再打开图例确认通道。放大框选接索区间，平移移动时间窗，游标读峰值与时刻，恢复视图回到全程。纵轴单位不同时分屏查看。",
ToWorkspace:"写入工作区｜将线接到记录口，填唯一变量名。运行后在仿真输出对象或工作区查找。时间序列用 Time 和 Data 对照，抽取可能漏掉窄峰。",
SubSystem:"子系统｜双击进入内部，按端口号核对父层连线。只看封装设置时右键打开模块参数。先定位输出，再从输出逆向找运算块。代码生成和转换选项保持原值。",
Inport:"输入端口｜在子系统内从这里往下游读。端口号对应父层输入序号。改号会改变接口映射，先对照名称、量纲和维度。",
Outport:"输出端口｜上游信号从这里送往父层同号输出。查找反馈时回到父层，沿该端口继续追踪。检查初始值和禁用时的输出。",
Mux:"信号合并｜多个同类型通道按端口顺序组成虚拟向量。把第一个输入写成 u(1)，依次核对后续索引；向量输入会占用多个元素。",
Demux:"信号拆分｜按顺序拆开向量。宽度 3 的输入按 [1 2] 拆成一个标量和一个两元素向量。总宽度必须匹配。",
Fcn:"表达式｜用 u 表示输入，用 u(1)、u(2) 读向量分量。先看上游 Mux 端口顺序，再代入一组数检验括号、根号和分母。",
MATLABFcn:"解释执行 MATLAB 函数｜按函数签名传入 u 和模型参数。打开同名 .m 文件，核对返回向量长度与下游 Demux 分配。不要把函数调用替换成脚本。",
'M-S-Function':"MATLAB S 函数｜名称填函数名，编辑打开源文件。按 P,C 顺序传参。先读 setup 配置，再对照 Outputs 与 Update 的执行时刻，最后进入控制算法文件。",
Saturate:"饱和限幅｜输入低于下界时输出下界，高于上界时输出上界。用负数、区间中点和超限值各测试一次。单边绳索张力下限通常取零。",
Terminator:"终止端｜把暂时不用的输出接到此处，明确该支路到此结束。没有数值要填。它不会把上游信号改成零。",
ZeroOrderHold:"零阶保持｜在采样时刻读取输入，保持到下一拍。采样周期为 5 ms 时，2 ms 出现的变化要到下一采样点才能反映。",
TransferFcn:"传递函数｜按 s 降幂填写系数。1/(0.02s+1) 填 [1] 和 [0.02 1]，单位阶跃约在 0.02 s 达到最终增量的 63%。",
Abs:"绝对值｜将 −3 和 3 都映射到 3。只用于幅值或限值判断，判断旋转方向时看上游原信号。",
RateLimiter:"变化率限制｜上升填正斜率，下降填负斜率。若上升为 10 A/s，5 ms 内最大上升 0.05 A。还要单独检查电流幅值上限。",
'Lookup_n-D':"多维查表｜第一输入定位行，第二输入定位列。编辑表和断点可检查网格；逐行比较不同转速列。查表前后还要区分电流动态、温升降额和机械功率。",
From:"读取标记｜在下拉框选择可见的 Goto 标记。更新标记重新扫描可选项，点蓝色来源定位发送端。跨页时以本机实际标签为准。",
Goto:"发送标记｜给输入信号命名，选择可见范围。刷新重查对应模块，蓝色链接定位接收端。全部重命名会联动关联的 From，阅读时不要点。",
Bias:"偏置｜输出等于输入加偏置。用初始位置抵消坐标原点时，代入起点应得到零行程，注意偏置符号。",
Math:"数学函数｜本模型的 Sqrt_Reference 存储为 sqrt。截图的旧模块窗口显示 exp，与模型读取结果有差异。请用下方命令核对，勿照图改成指数函数。先检查根号内是否非负。"
}
const fields={}
for(let row of `Value 常量值 填标量、向量或工作区表达式，单位跟随输出信号
VectorParams1D 将向量参数解释为一维向量 勾选后行列向量按一维处理，保留矩阵方向时取消
SampleTime 采样时间 单位秒，−1 继承，0 连续，正常数为周期，inf 表示常量采样
Gain 增益 给出比例系数，负号改变方向
Multiplication 乘法 逐元素按对应分量相乘，矩阵乘法须核对行列与左右次序
Inputs 输入设置 Sum 用正负号指定运算，竖线留间隔。Product 用星号和斜线指定乘除。Mux 可填输入数或宽度向量
Outputs 输出数目 填输出数量或各路宽度，检查拆分顺序
DisplayOption 显示方式 选择条形或信号等图标样式，便于看清接线
IconShape 图标形状 圆形或矩形影响端口排布
CollapseMode 折叠模式 单输入时决定沿全部元素还是指定维度归约
CollapseDim 折叠维度 指定归约轴，1 沿第一维
ExternalReset 外部重置 选择触发边沿或电平，启用后需连接复位信号
InitialConditionSource 初始条件来源 内部用本框的数值，外部从新增端口读取
InitialCondition 初始条件 填起始状态，单位同积分输出。变化率限制器离散模式下用作初始参考
InitialConditionSetting 初始条件设置 选择初值按输出或内部状态解释，自动由执行环境确定
LimitOutput 限制输出 勾选后设置积分饱和上下界
UpperSaturationLimit 饱和上限 状态允许达到的最大值
LowerSaturationLimit 饱和下限 状态允许达到的最小值
WrapState 绕回状态 越过边界后回到周期区间，适用于周期角度
WrappedStateUpperValue 绕回上界 周期区间上端
WrappedStateLowerValue 绕回下界 周期区间下端
ShowSaturationPort 显示饱和端口 输出上限、未饱和、下限状态 1、0、−1
ShowStatePort 显示状态端口 引出内部状态供反馈或复位逻辑读取
AbsoluteTolerance 绝对容差 连续求解中约束小状态的局部误差，auto 交由求解器
IgnoreLimit 线性化时忽略限制和重置 仅影响线性化处理，时域仿真仍执行限制
ZeroCross 启用过零检测 让连续求解器定位切换边界或过零时刻
ContinuousStateAttributes 状态名称 用于区分连续状态，留空由系统命名
IntegratorMethod 积分器方法 选择前向、后向欧拉或梯形方法，累加模式要另核对时间因子
gainval 增益值 离散积分输入比例，避免重复乘采样时间
StateName 状态名称 给离散记忆量命名
StateMustResolveToSignalObject 必须解析为信号对象 要求同名 Simulink.Signal 存在
relop 运算符 选择大于、小于或等于，注意等号是否包含端点
const 常量 与输入同量纲的判定阈值
VariableName 变量名称 使用有效 MATLAB 变量名，记录多路时避免重复
MaxDataPoints 将数据点限制为最后 只保留末尾指定点数，inf 保存全部
Decimation 抽取 每隔 N 个采样点保存一个，1 表示全留
SaveFormat 保存格式 时间序列保留时间，数组适合按列处理
Save2DSignal 二维信号保存方式 选择按时间堆叠矩阵的方式
FixptAsFi 将定点数据记录为fi 保留定点类型及缩放信息
Port 端口号 与父层端口一一对应，从 1 开始
IconDisplay 图标显示 控制图标上显示端口号、标记或信号等信息
OutputFunctionCall 输出函数调用 用事件触发下游执行，普通数值通道关闭
Unit 单位 填物理量单位或继承，SI 和 English 链接提供单位选项
PortDimensions 端口维度 −1 继承，标量填 1，矩阵可填行列向量
VarSizeSig 可变大小信号 控制运行中是否允许维度改变
SignalType 信号类型 指定实数、复数或自动判断
LatchByDelayingOutsideSignal 通过延迟外部信号锁存输入 用延迟保存外部输入，可能改变反馈时序
LatchInputForFeedbackSignals 锁存反馈输入 在适用的触发执行环境中保持反馈值
OutputWhenDisabled 禁用时的输出 保持上次值或复位到初始输出
InitialOutput 初始输出 首次执行前或复位时的输出值
Expr 表达式 输入 u 或向量索引，核对函数定义域
MATLABFcn MATLAB函数 填可执行的函数调用及参数，检查路径
OutputDimensions 输出维度 指定函数返回值大小，与下游拆分一致
OutputSignalType 输出信号类型 控制实数、复数或自动推断
Output1D 将二维结果降为一维 将行或列向量转换为一维输出
FunctionName S函数名称 填实现函数名，不带扩展名
Parameters 参数 按函数声明用逗号分隔，保持顺序
UpperLimit 上限 输入超过此值时削到此值
LowerLimit 下限 输入低于此值时抬到此值
LinearizeAsGain 线性化时视为增益 在线性分析中按单位增益近似
Numerator 分子系数 按降幂列出，缺项补零
Denominator 分母系数 最高次系数非零，阶次不能低于分子
ParameterTunability 参数可调性 控制仿真中系数能否更改，自动交由工具选择
RisingSlewLimit 上升沿压摆率 输出每秒最大上升量
FallingSlewLimit 下降沿压摆率 输出每秒下降斜率下界，通常为负
SampleTimeMode 采样时间模式 继承输入节拍或选择连续处理
GotoTag Goto标记 发送与接收标签必须完全一致
TagVisibility 标记可见性 本地限同层，限定作用域需可见性块，全局仍受非虚拟边界限制
Bias 偏置 与输入同单位的加数
Operator 函数 选择数学运算，根号需核对定义域
AlgorithmMethod 算法方法 控制计算实现与精度
OutMin 输出最小值 声明预期信号下界，空数组表示未指定，实际截断请看限幅块
OutMax 输出最大值 声明预期信号上界，用于范围检查与定点设计
OutDataTypeStr 输出数据类型 继承上游或显式指定 double、boolean 等
ParamMin 参数最小值 声明增益参数的预期下界
ParamMax 参数最大值 声明增益参数的预期上界
ParamDataTypeStr 参数数据类型 控制系数的数值表示与精度
AccumDataTypeStr 累加器类型 控制求和中间累积精度
InputSameDT 要求输入类型相同 勾选后各输入须兼容同一数据类型
LockScale 锁定数据类型 防止定点工具自动更改类型设置
RndMeth 整数舍入模式 选择向下、最近等规则处理小数
SaturateOnIntegerOverflow 整数溢出饱和 超出表示范围时钳位到端点，关闭时可能回绕
NumberOfTableDimensions 表维数 对应自变量个数，二维表有行列两个方向
DataSpecification 数据设定 选择直接提供表和断点或使用查表对象
BreakpointsSpecification 断点设定 显式列出节点或用起点与间距定义均匀网格
SupportTunableTableSize 支持可调大小 允许在支持的条件下调整有效表尺寸
TableSource 表数据来源 选择对话框表达式或输入端口
Table 表数据 填力矩矩阵，行数和列数分别对应两组断点长度
BreakpointsForDimension1Source 断点1来源 第一轴从窗口或输入信号获取
BreakpointsForDimension2Source 断点2来源 第二轴从窗口或输入信号获取
BreakpointsForDimension1 断点1 电流节点，按严格递增顺序填写，单位 A
BreakpointsForDimension2 断点2 角速度节点，单位 rad/s，避免直接填 rpm
InterpMethod 内插方法 两断点之间如何取值，线性按距离加权
ExtrapMethod 外插方法 越界时裁剪至边界或延长末段趋势
IndexSearchMethod 索引搜索方法 二分适合大表，线性适合邻近查找
BeginIndexSearchUsingPreviousIndexResult 从上次索引开始 使用上一拍区间作为搜索起点
UseLastTableValue 使用末尾表值 输入达到或超过末节点时取末值
RemoveProtectionInput 假设输入在范围内 可能省掉边界保护，未确认范围时保留保护
DiagnosticForOutOfRangeInput 越界诊断 选择无、警告或错误
ApplyAccurateEfficientRounding 高效舍入 允许适用的定点舍入优化
UseOneInputPortForAllInputData 共用输入端口 将多个坐标合并为同一向量输入
TableDataTypeStr 表数据类型 控制表值存储精度
TableMin 表最小值 声明表内数值下界
TableMax 表最大值 声明表内数值上界
FractionDataTypeStr 区间比类型 控制内插位置比例精度
IntermediateResultsDataTypeStr 中间结果类型 控制计算的临时精度
InternalRulePriority 内部规则优先级 继承类型时选择速度或精度优先
ShowPortLabels 显示端口标签 选择从端口图标或信号读取接口文字
Permissions 读写权限 控制内部内容能否查看和编辑
ErrorFcn 错误回调函数名称 出错时调用指定处理函数，普通练习留空
PermitHierarchicalResolution 允许层次解析 决定是否向上级查找符号
TreatAsAtomicUnit 视为原子单元 作为一个执行单元调度，可能改变执行约束
TreatAsGroupedWhenPropagatingVariantConditions 传播变体条件时分组 将内部块作为一组处理变体条件
RTWSystemCode 函数打包 代码生成时选择内联或函数封装，虚拟子系统可能置灰
ReferencedSubsystem 引用子系统文件 转换按钮将内容迁入独立文件，学习时无需转换
NumInputPorts 输入端口数 决定接入多少路信号
LayoutDimensionsString 布局 以行列指定显示区数量
OpenAtSimulationStart 启动时打开 运行时自动弹出示波器
TimeSpan 时间跨度 横轴显示的时间长度
TimeUnits 时间单位 改变时间轴的显示单位
AxesScaling 坐标轴缩放 自动或手动调整显示范围
ActiveDisplayYMinimum 纵轴下界 当前显示区最低可见值
ActiveDisplayYMaximum 纵轴上界 当前显示区最高可见值
ShowLegend 图例 用标签辨认多条曲线
ShowGrid 网格 添加读数参考线
DataLogging 数据记录 是否额外保存示波器数据
DataLoggingVariableName 记录变量名 指定输出名称
DataLoggingSaveFormat 记录格式 选择仿真记录的组织方式`.split('\n')){
let [key,label,...words]=row.split(' ');fields[key]=[label,words.join(' ')]}
for(let i of [1,2])for(let k of ['DataTypeStr','Min','Max'])fields['BreakpointsForDimension'+i+k]=['断点 '+i+({DataTypeStr:' 类型',Min:' 最小值',Max:' 最大值'})[k],'指定该轴的存储类型或声明范围，实际网格由断点向量决定']

extra.BreakpointsForDimension3Source=['第三轴来源','只有三维及以上的表才需要配置第三个坐标来源。']
