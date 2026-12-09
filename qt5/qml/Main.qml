import QtQuick 2.12
import "Catalog.js" as C
Rectangle {
    id: app
    width:1280; height:800; color:"#b3cbdc"
    property string page:"boot"
    property string locale: startupLanguage
    property var d:C.data
    property var titles:({boot:"开机欢迎",recovery:"开机恢复",selftest:"系统自检",main:"待机",mode:"模式选择",parameters:"参数设置",alarmSettings:"报警设置",surgery:"手术类型",patient:"患者信息",trend:"趋势查看",time:"时间设置",debug:"设备调试",debugDetail:"调试参数",help1:"耗材安装",help2:"耗材安装",help3:"简明操作流程",help4:"常见故障排除",video:"操作视频",alarmLog:"报警记录",printRecord:"运行记录打印预览"})
    property var menu:["mode","parameters","alarmSettings","patient","trend","time","main"]
    property var stages:["进血","清洗","清空","浓缩","回血"]
    property string stage:"待机"
    property bool paused:false
    property int mode:0
    property int draftMode:0
    property bool dropdown:false
    property bool confirmMode:false
    property string notice:""
    property int progress:0
    property string result:""
    property string helpReturn:"main"
    property string recordReturn:"main"
    property var alarms:[]
    readonly property var alarm: alarms.filter(function(a){return a.level==="critical"})[0]||alarms[0]||null
    property var readings:({feed:null,wash:null,empty:null,waste:null,speed:null})
    property var parameters:[null,null,null,null,null,225]
    property var alarmValues:[null,null,null,null,null,null,null,null]
    property int cup:225
    property int paramIndex:0
    property int alarmIndex:0
    property var people:["","","","",""]
    property int focusField:0
    property var clockValues:[2026,11,18,10,30,0]
    property int clockField:0
    property int diagnostic:0
    property int surgeryIndex:-1
    property int savedIndex:-1
    property var profiles:[[],[],[],[],[],[],[]]
    property var ranges:[null,null,null]
    property var editValues:null
    property var events:[]
    property int recordOffset:0
    property url mediaSource: startupVideo
    signal printRequested(string report)
    function tr(s){return locale==="en"?(C.en[s]||s):s}
    function display(v){return v===null||v===undefined||v===""?"— —":String(v)}
    function replace(a,i,v){var b=a.slice(); b[i]=v;return b}
    function toast(s){notice=tr(s); noticeTimer.restart()}
    function showNotice(index){if(d.messages[index]) toast(d.messages[index])}
    function log(s,info){events=[{time:Qt.formatDateTime(new Date(),"yyyy-MM-dd hh:mm"),name:s,detail:info||"界面演示操作"}].concat(events);recordOffset=0}
    function navigate(p){
        if(p==="selftest"){selfTimer.stop();progress=0;result=""}
        if(p==="selftestPass"||p==="selftestFail"){selfTimer.stop();progress=100;result=p==="selftestPass"?"pass":"fail";p="selftest"}
        if(!titles.hasOwnProperty(p))return
        if(p!=="selftest")selfTimer.stop()
        if(page==="surgery"&&p!=="help1"&&editValues!==null)cancelEdit()
        dropdown=false;confirmMode=false;notice="";page=p
        if(p==="mode")draftMode=mode
    }
    function startSelf(){result="";progress=0;navigate("selftest");selfTimer.restart()}
    function runStage(s){stage=s;paused=false;log(s)}
    function pauseRun(){if(stage==="待机"||stage==="停止"){toast("当前未运行");return}paused=!paused;log(paused?"暂停":"继续")}
    function requestMode(){dropdown=false;if(d.modes[draftMode].icon==="noWash")confirmMode=true;else applyMode()}
    function applyMode(){mode=draftMode;log("模式切换",d.modes[mode].name);navigate("main")}
    function record(p){recordReturn=page;navigate(p)}
    function setMeasurements(values){var b=Object.assign({},readings);Object.keys(b).forEach(function(k){if(values.hasOwnProperty(k))b[k]=values[k]});readings=b}
    function setParameters(values) {
        var incoming = parameters.slice()
        values.slice(0,6).forEach(function(v,i) {
            if (i === 5) {
                if (v !== 125 && v !== 225) return
                cup = v
            }
            incoming[i] = v
        })
        parameters = incoming
    }
    function setAlarmSettings(values){var a=alarmValues.slice();values.slice(0,8).forEach(function(v,i){a[i]=v});alarmValues=a}
    function showAlarm(id){var a=d.alarms.filter(function(x){return x.id===id})[0];if(a&&!alarms.some(function(x){return x.id===id}))alarms=alarms.concat([a])}
    function clearAlarm(id){alarms=alarms.filter(function(x){return x.id!==id})}
    function setSurgeryRanges(values){ranges=[0,1,2].map(function(i){var r=values[i];return r&&typeof r.min==="number"&&isFinite(r.min)&&typeof r.max==="number"&&isFinite(r.max)&&r.max>=r.min&&typeof r.step==="number"&&isFinite(r.step)&&r.step>0?r:null})}
    function setSurgeryProfile(i,a){if(i<0||i>=profiles.length)return;var v=profiles[i].slice();a.slice(0,3).forEach(function(n,j){if(n===null||typeof n==="number"&&isFinite(n))v[j]=n});profiles=replace(profiles,i,v);if(i===surgeryIndex)selectSurgery(i)}
    function selectSurgery(i){surgeryIndex=i;var a=parameters.slice();[4,3,2].forEach(function(k,j){a[k]=profiles[i][j]===undefined?null:profiles[i][j]});parameters=a}
    function cancelEdit(){editValues=null;surgeryIndex=savedIndex}
    function editPreset(){
        if(editValues===null){savedIndex=surgeryIndex;if(surgeryIndex<5)surgeryIndex=5;editValues=profiles[surgeryIndex].slice();return}
        var a=[0,1,2].map(function(i){var n=editValues[i];return n===""||n==null?null:Number(n)})
        if(a.some(function(v,i){return v!==null&&(!isFinite(v)||v<(ranges[i]?ranges[i].min:0)||(ranges[i]&&v>ranges[i].max))})){toast("请输入有效数值");return}
        editValues=null;setSurgeryProfile(surgeryIndex,a)
    }
    function stepPreset(i,dir){if(surgeryIndex<0){toast("请先选择手术类型");return}var a=(editValues||profiles[surgeryIndex]).slice(),r=ranges[i];if(!r||a[i]==null||a[i]===""){toast("设备尚未提供数值范围");return}a[i]=Math.min(r.max,Math.max(r.min,Number(a[i])+dir*r.step));if(editValues!==null)editValues=a;else setSurgeryProfile(surgeryIndex,a)}
    function tickClock(dir){var a=clockValues.slice(),i=clockField,max=[2099,12,new Date(a[0],a[1],0).getDate(),23,59,59];a[i]=Math.max([1970,1,1,0,0,0][i],Math.min(max[i],a[i]+dir));a[2]=Math.min(a[2],new Date(a[0],a[1],0).getDate());clockValues=a}
    function reportText(){return ["BW-8200C",tr("患者病历号")+"   "+display(people[0]),tr("运行模式")+"   "+tr(d.modes[mode].name),tr("进血量")+"   "+display(readings.feed)+" mL",tr("清洗量")+"   "+display(readings.wash)+" mL",tr("清空量")+"   "+display(readings.empty)+" mL"].join("\n\n")}
    Timer {id:selfTimer;interval:500;repeat:true;onTriggered:{progress=Math.min(100,progress+14);if(progress===100){result="pass";stop()}}}
    Timer {id:noticeTimer;interval:4000;onTriggered:notice=""}
    Component.onCompleted:navigate(startupScreen)
    Item {
        id:screen; focus:true; Keys.onEscapePressed:{if(confirmMode)confirmMode=false;else dropdown=false}
        width:1280;height:800;anchors.centerIn:parent;scale:Math.min(app.width/1280,app.height/800)
        Rectangle{anchors.fill:parent;color:"#c5dff4"}
        Loader {
            enabled:!confirmMode&&!dropdown
            anchors.fill:parent
            source: page==="boot"||page==="recovery"||page==="selftest"?"Startup.qml":page==="main"?"Dashboard.qml":menu.indexOf(page)>=0||page==="surgery"?"Settings.qml":"Service.qml"
        }
        Rectangle {
            enabled:!confirmMode;visible:page==="main"||menu.indexOf(page)>=0||page==="surgery"||page.indexOf("help")===0
            width:1280;height:138;gradient:Gradient{GradientStop{position:0;color:"#92b4d5"}GradientStop{position:1;color:"#789ec2"}}
            AlarmButton{x:26;y:40;width:56;height:56;visible:page==="main";accessibleLabel:tr("查看报警");onTapped:record("alarmLog")}
            Key{x:98;y:40;width:186;height:56;visible:page==="main";symbol:d.modes[mode].icon;horizontal:true;label:tr(d.modes[mode].name)+"  ▾";actionName:"mode-dropdown";onTapped:{draftMode=mode;dropdown=!dropdown}}
            Key{x:32;y:40;width:56;height:56;round:true;visible:page==="surgery";symbol:"back";actionName:"preset-back";onTapped:navigate("parameters")}
            Image{x:page==="surgery"?104:32;y:44;width:55;height:50;fillMode:Image.PreserveAspectFit;source:"../assets/brand-icon.png";visible:page!=="main"&&page.indexOf("help")!==0}
            Label{x:page==="surgery"?175:page.indexOf("help")===0?32:101;y:38;width:425;height:62;text:tr(titles[page]||"");size:32;font.bold:true;visible:page!=="main"}
            Key{x:996;y:24;width:88;height:88;round:true;tone:paused?"primary":"pause";label:tr(paused?"继续":"暂停");symbol:paused?"play":"pause";actionName:"pause";onTapped:pauseRun()}
            Key{x:1094;y:24;width:88;height:88;round:true;tone:"danger";label:tr("停止");symbol:"stop";actionName:"stop";onTapped:runStage("停止")}
            Key{x:1198;y:40;width:56;height:56;round:true;symbol:"help";actionName:"help";onTapped:{if(page.indexOf("help")!==0)helpReturn=page;navigate("help1")}}
        }
        Rectangle {
            enabled:!confirmMode&&!dropdown;visible:menu.indexOf(page)>=0||page==="surgery";y:680;width:1280;height:120;color:"#84a8ca"
            Repeater{model:7;Key{
                property bool home:page==="main"
                x:index*1280/7+10;y:14;width:1280/7-20;height:89
                label:tr(home?["进血","清洗","清空","浓缩","回血","打印","菜单"][index]:["模式选择","参数设置","报警设置","患者信息","趋势查看","时间设置","主界面"][index])
                symbol:(home?["drop","drop","empty","concentrate","return","print","menu"]:["grid","tools","bell","patient","chart","clock","home"])[index]
                selected:home?stage===stages[index]:(page==="surgery"?"parameters":page)===menu[index];actionName:"nav-"+index
                onTapped:{if(!home)navigate(menu[index]);else if(index<5)runStage(stages[index]);else if(index===5)record("printRecord");else navigate("mode")}
            }}
        }
        Rectangle{visible:!!alarm;x:320;y:28;width:640;height:82;radius:16;color:alarm&&alarm.level==="critical"?"#9d2137":"#854a12"
            Image{x:16;y:22;width:38;height:38;source:alarm?"../assets/icons/"+alarm.level+".svg":""}
            Label{x:70;y:5;width:556;height:30;text:alarm?tr("报警")+" · "+alarms.length:"";size:15;color:"white"}
            Label{x:70;y:34;width:556;height:40;text:alarm?tr(alarm.name):"";size:22;color:"white";font.bold:true}
        }
        MouseArea{anchors.fill:parent;visible:dropdown;onClicked:dropdown=false}
        Panel{x:98;y:102;width:306;height:340;visible:dropdown
            Column{x:12;y:12;spacing:4;Repeater{model:d.modes;Key{width:282;height:47;label:tr(modelData.name);selected:draftMode===index;onTapped:draftMode=index}}}
            Label{x:16;y:216;width:274;height:54;text:tr(d.modes[draftMode].description);size:15}
            Key{x:12;y:278;width:135;height:48;label:tr("取消");onTapped:dropdown=false}
            Key{x:154;y:278;width:140;height:48;label:tr("确认");tone:"primary";onTapped:requestMode()}
        }
        Rectangle{anchors.fill:parent;color:"#880c2639";visible:confirmMode
            MouseArea{anchors.fill:parent}
            Panel{width:530;height:240;anchors.centerIn:parent
                Label{x:28;y:25;width:475;height:46;text:tr("不清洗")+" · "+tr("模式选择");font.bold:true;size:28}
                Label{x:28;y:85;width:474;height:60;text:tr(d.modes[3].description)}
                Key{x:32;y:158;width:211;height:55;label:tr("取消");onTapped:confirmMode=false}
                Key{x:285;y:158;width:211;height:55;label:tr("确认切换");tone:"danger";onTapped:applyMode()}
            }
        }
        Rectangle{visible:notice!=="";x:(1280-width)/2;y:624;width:Math.min(850,msg.implicitWidth+56);height:48;radius:14;color:"#213f58"
            Label{id:msg;anchors.centerIn:parent;text:notice;color:"white"}}
    }
}
