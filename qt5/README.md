# BW-8200C 蓝色机器界面 · Qt 5

本工程用 Qt Quick / QML 实现 1280 × 800 界面，以 C++ 启动。Qt Creator 打开 `bw8200c.pro`，选择目标设备使用的 Qt 5 Kit 构建。机器端使用编译时嵌入的 QML、图标、照片和文案。

## Linux 构建与启动

需要 Qt 5.12 及以上的 Qt 5 工具链、C++ 编译器、Qt Quick 2、QML、Widgets、PrintSupport、Multimedia 和 SVG 图像插件。安装相应 Qt Quick 和 Qt Multimedia 的 QML 运行模块，以及可显示中文的系统字体。交叉编译时，使用目标设备 SDK 的 qmake。

```sh
mkdir -p build
cd build
qmake ../bw8200c.pro
make -j4
./bw8200c --fullscreen
```

默认从开机欢迎开始。按「开机自检」运行演示流程，通过后按「进入主界面」。直接访问使用 `--screen`，例如 `./bw8200c --screen recovery`、`./bw8200c --screen debugDetail --lang en`。语言默认为中文；Qt 多媒体通过 `--video /path/to/operation.mp4` 接收本地视频，播放能力取决于目标系统的解码器。打印页调用 Qt 打印对话框。

| 画面 | 启动标识 |
| --- | --- |
| 开机欢迎、恢复、自检 | boot、recovery、selftest |
| 自检结果示例 | selftestPass、selftestFail |
| 主界面及设置 | main、mode、parameters、surgery、alarmSettings、patient、trend、time |
| 调试及记录 | debug、debugDetail、alarmLog、printRecord |
| 帮助及视频 | help1、help2、help3、help4、video |

## 本机浏览器审核

可选的 `preview/` 使用 PyQt5 加载与机器端相同的 QML。浏览器接收 Qt 绘制的画面，点按、输入、滚动由 Qt 处理。该服务仅绑定本机 127.0.0.1；页面和语言选择器仅出现在浏览器审核栏。多个标签页共享同一次预览会话。预览中的打印操作导出 PDF。

```sh
python3 -m venv .venv
. .venv/bin/activate
pip install PyQt5==5.15.11
python preview/local.py --port 8255
```

打开 http://127.0.0.1:8255/ 。可在网址末尾附加 `?screen=recovery` 或 `?screen=debug&lang=en`。点击界面后可用键盘输入，也可通过患者页的屏内键盘录入。

## 接入边界

Qt 根对象（`QQuickView::rootObject()`）对外提供 `navigate(page)`、`setMeasurements(map)`、`setParameters(values)`、`setAlarmSettings(values)`、`setSurgeryProfile(index, values)`、`setSurgeryRanges(ranges)`、`showNotice(index)`、`showAlarm(id)`、`clearAlarm(id)`。Qt 调用方通过队列将设备更新派发到界面线程。测量字段为 feed、wash、empty、waste（mL）与 speed（mL/min），未经提供的数值显示为横线。报警按源项目的 A01 至 A16 映射，较高优先级先显示。手术参数步长和范围由设备接入方提供。

本次交付为界面及演示状态；自检进度来自演示计时器。真实自检、传感器、硬件控制指令、打印驱动和实机验证由目标设备接入阶段完成。
