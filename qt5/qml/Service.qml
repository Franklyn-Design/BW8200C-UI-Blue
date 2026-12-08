import QtQuick 2.12
import "Catalog.js" as C
Item {
    readonly property bool isHelp:page.indexOf("help")===0
    readonly property int helpIndex:isHelp?Number(page.slice(-1))-1:0
    Rectangle{visible:!isHelp&&page!=="video";width:1280;height:104;color:"#88acca"
        Label{x:40;y:16;width:740;height:70;text:tr(titles[page]||"");size:32;font.bold:true}
        Key{x:1088;y:20;width:160;height:56;label:tr(page==="debug"?"打印":"返回");symbol:page==="debug"?"print":"back";horizontal:true
            onTapped:{if(page==="debug")record("printRecord");else navigate(page==="debugDetail"?"debug":recordReturn)}}
    }
    Item{anchors.fill:parent;visible:page==="debug"
        Panel{x:32;y:136;width:776;height:447
            Label{x:24;y:16;text:tr("状态显示");size:23;font.bold:true}
            Repeater{model:["上称重检测","下称重检测","红灯检测","绿灯检测","气泡检测","血层检测","离心井盖","上漏液","下漏液"];Item{x:24;y:62+index*40
                Label{width:300;text:tr(modelData)}Label{x:350;text:index===0?"0":index===1?"7000":"— —"}Label{x:555;text:index===0?"500":index===1?"9000":"— —"}
            }}
        }
        Repeater{model:["系统操作","模式选择","电机测试"];Panel{x:840;y:136+index*200;width:408;height:index===2?241:173;Label{x:24;y:14;text:tr(modelData);size:20;font.bold:true}}}
        Key{x:880;y:200;width:164;height:64;label:tr("系统停止");tone:"danger";onTapped:toast("系统停止指令预览")}
        Key{x:1060;y:200;width:164;height:64;label:tr("系统设置");symbol:"gear";horizontal:true;onTapped:navigate("debugDetail")}
        Repeater{model:["手动模式","自动模式"];Key{x:880+180*index;y:400;width:164;height:64;label:tr(modelData);selected:draftMode===1-index;onTapped:draftMode=1-index}}
        Repeater{model:["离心电机","1","3","2"];Key{x:880+180*(index%2);y:600+84*Math.floor(index/2);width:164;height:64;label:tr(modelData);onTapped:toast("参数未载入")}}
        Panel{x:32;y:602;width:778;height:177;Label{x:24;y:14;text:tr("运行操作");font.bold:true}}
        Repeater{model:["时间","进血","清洗","清空"];Key{x:56+160*index;y:664;width:140;height:80;label:tr(modelData);symbol:["clock","drop","drop","empty"][index];onTapped:{if(index===0)navigate("time");else toast("参数未载入")}}}
        Repeater{model:2;Key{x:712;y:628+68*index;width:96;height:48;symbol:index?"down":"up";onTapped:toast("设备尚未提供数值范围")}}
    }
    Item{anchors.fill:parent;visible:page==="debugDetail"
        Panel{x:32;y:139;width:690;height:498;Label{x:26;y:24;text:tr("项目选择");size:22;font.bold:true}
            Repeater{model:d.parameters;Key{x:24;y:80+index*64;width:638;height:55;label:(index+1)+"     "+tr(modelData.name);selected:diagnostic===index;onTapped:diagnostic=index}}
        }
        Panel{x:750;y:139;width:498;height:498;Label{x:26;y:36;text:tr("当前项目");size:20}Label{x:26;y:105;text:tr(d.parameters[diagnostic].name);size:32;font.bold:true}Label{x:26;y:196;text:"— —    "+d.parameters[diagnostic].unit;size:31}}
        Repeater{model:2;Key{x:864+184*index;y:488;width:160;height:64;label:tr(index?"减少":"增加");onTapped:toast("设备尚未提供数值范围")}}
        Repeater{model:2;Key{x:56+156*index;y:680;width:132;height:56;symbol:index?"down":"up";onTapped:diagnostic=(diagnostic+(index?1:5))%6}}
        Key{x:1048;y:652;width:176;height:72;label:tr("确定");tone:"primary";onTapped:toast("本次设置已保留")}
    }
    Item{anchors.fill:parent;visible:page==="printRecord"||page==="alarmLog"
        Panel{x:32;y:140;width:1216;height:510
            Flickable{x:25;y:24;width:parent.width-50;height:parent.height-48;clip:true;contentHeight:recordBody.height
                Label{id:recordBody;width:parent.width;text:page==="printRecord"?reportText():alarms.length?alarms.map(function(a){return a.id+"     "+tr(a.name)}).join("\n\n"):tr("当前无报警");size:22}
            }
        }
        Key{x:1056;y:687;width:192;height:70;tone:"primary";visible:page==="printRecord";label:tr("打印");symbol:"print";horizontal:true;onTapped:app.printRequested(reportText())}
    }
    Item{anchors.fill:parent;visible:isHelp
        Panel{x:32;y:155;width:1004;height:602}
        Flickable{id:scroll;x:54;y:175;width:960;height:563;clip:true;contentWidth:width;contentHeight:helpText.height+photoRow.height+30
            Label{id:helpText;width:scroll.width;size:19;textFormat:Text.RichText;text:(locale==="en"?C.helpEn:C.helpZh)[helpIndex];wrapMode:Text.Wrap}
            Row{id:photoRow;y:helpText.height+15;spacing:10;height:helpIndex<2?162:0
                Repeater{model:helpIndex===0?[1,2,3,4]:helpIndex===1?[5,6]:[];Item{width:218;height:160
                    Image{width:218;height:132;source:"../assets/help-"+modelData+".jpg";fillMode:Image.PreserveAspectFit}
                    Label{y:134;width:218;text:(locale==="en"?"Fig. ":"图 ")+modelData;horizontalAlignment:Text.AlignHCenter;size:15}
                }}
            }
        }
        Connections{target:app;onPageChanged:scroll.contentY=0}
        Label{x:1089;y:245;text:"0"+(helpIndex+1)+" / 04";size:24}
        Repeater{model:["前页","后页","返回"];Key{x:1089;y:511+index*83;width:157;height:63;label:tr(modelData);visible:index===2|| (index===0?helpIndex>0:helpIndex<3);onTapped:navigate(index===2?helpReturn:"help"+(helpIndex+(index===0?0:2)))}}
    }
    Loader{anchors.fill:parent;active:page==="video";source:"VideoPage.qml"}
}
