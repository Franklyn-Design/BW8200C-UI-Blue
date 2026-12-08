import QtQuick 2.12
Item {
    readonly property bool alarmPage:page==="alarmSettings"
    readonly property var items:alarmPage?d.alarmsSettings:d.parameters
    readonly property var vals:alarmPage?alarmValues:parameters
    readonly property int sel:alarmPage?alarmIndex:paramIndex
    Item{visible:page==="mode";anchors.fill:parent
        Label{x:195;y:190;text:tr("选择运行模式");size:22}
        Repeater{model:d.modes;Item{x:196+246*index;y:296;width:145;height:180
            Key{width:141;height:123;symbol:modelData.icon;iconSize:44;selected:draftMode===index;actionName:"mode-"+index;onTapped:draftMode=index}
            Label{y:134;width:141;text:tr(modelData.name);horizontalAlignment:Text.AlignHCenter;font.bold:true}
        }}
        Label{x:80;y:514;width:830;height:85;text:tr(d.modes[draftMode].name)+"\n"+tr(d.modes[draftMode].description);size:21}
        Key{x:1107;y:533;width:157;height:48;tone:"primary";label:tr("确认");actionName:"mode-confirm";onTapped:requestMode()}
        Key{x:1107;y:604;width:157;height:48;label:tr("取消");onTapped:navigate("main")}
    }
    Item{visible:page==="parameters"||alarmPage;anchors.fill:parent
        Label{x:40;y:155;text:tr(alarmPage?"报警项目":"运行参数")+"   "+vals.filter(function(v){return v!=null}).length+" / "+vals.length;size:18}
        Repeater{model:items;Key{
            property bool wide:alarmPage&&index>=6
            x:40+(wide?(index-6)*384:(index%3)*256);y:199+Math.floor(index/3)*135
            width:wide?368:240;height:121;selected:index===sel
            label:tr(modelData.name)+"\n"+display(vals[index])+"  "+modelData.unit
            actionName:"param-"+index;onTapped:{if(alarmPage)alarmIndex=index;else paramIndex=index}
        }}
        Key{visible:!alarmPage;x:40;y:469;width:240;height:121;label:tr("手术类型选择&自定义")+"   ›";actionName:"surgery";onTapped:navigate("surgery")}
        Repeater{model:2;Key{x:880;y:192+index*146;width:348;height:126;symbol:index?"down":"up";iconSize:32;actionName:index?"adjust-down":"adjust-up";onTapped:{if(!alarmPage&&sel===5)parameters=replace(parameters,5,index?125:225);else toast("设备尚未提供数值范围")}}}
        Key{x:880;y:492;width:348;height:60;label:tr("确认");tone:"primary";onTapped:{if(!alarmPage)cup=parameters[5];toast("本次设置已保留")}}
        Key{x:880;y:574;width:348;height:64;label:tr("复位");onTapped:{if(alarmPage)alarmValues=d.alarmsSettings.map(function(i){return i.value});else{parameters=d.parameters.map(function(i){return i.value});cup=225;surgeryIndex=-1}}}
    }
    Item{visible:page==="surgery";anchors.fill:parent
        Row{x:32;y:171;spacing:14;Repeater{model:d.surgeryTypes;Key{width:161;height:106;label:tr(modelData);selected:surgeryIndex===index;enabled:editValues===null;onTapped:selectSurgery(index)}}}
        
        Key{x:809;y:308;width:189;height:54;visible:editValues!==null;label:tr("取消");onTapped:cancelEdit()}
        Key{x:1015;y:308;width:233;height:54;label:tr(editValues===null?"自定义编辑":"保存编辑");tone:"primary";onTapped:editPreset()}
        Repeater{model:d.surgeryFields;Panel{
            property int field:index
            x:32+index*410;y:411;width:394;height:235
            Label{x:18;y:15;width:350;height:44;text:tr(modelData.name);size:22;font.bold:true}
            Label{x:20;y:76;text:display((profiles[surgeryIndex]||[])[field])+"  "+modelData.unit;visible:editValues===null;size:24}
            Rectangle{x:20;y:75;width:208;height:46;radius:7;color:"white";border.color:"#83a8c7";visible:editValues!==null
                TextInput{anchors.fill:parent;anchors.margins:7;font.pixelSize:20;verticalAlignment:TextInput.AlignVCenter;clip:true
                    text:editValues&&editValues[field]!=null?String(editValues[field]):"";inputMethodHints:Qt.ImhFormattedNumbersOnly
                    onTextEdited:{if(editValues!==null)editValues=replace(editValues,field,text)}}
            }
            Row{x:20;y:152;spacing:18;Repeater{model:2;Key{width:150;height:55;symbol:index?"down":"up";onTapped:stepPreset(field,index?-1:1)}}}
        }}
    }
    Item{visible:page==="patient";anchors.fill:parent
        readonly property var fields:[["患者病历号",52,172,200,544],["科室",796,172,880,344],["患者姓名",52,252,200,328],["性别",560,252,624,120],["年龄",796,252,880,120]]
        Panel{x:32;y:150;width:1216;height:181}
        Repeater{model:parent.fields;Item{x:modelData[1];y:modelData[2];width:modelData[3]+modelData[4]-x;height:44
            Label{width:modelData[3]-parent.x-8;height:44;text:tr(modelData[0]);size:17;font.bold:true}
            Rectangle{x:modelData[3]-parent.x;width:modelData[4];height:44;radius:8;color:"white";border.color:focusField===index?"#377db4":"#a8bdcc"
                TextInput{anchors.fill:parent;anchors.margins:8;clip:true;verticalAlignment:TextInput.AlignVCenter;font.pixelSize:19;text:people[index];maximumLength:index===4?3:40
                    onActiveFocusChanged:if(activeFocus)focusField=index
                    onTextEdited:people=replace(people,index,text)}
            }
        }}
        Label{x:880;y:220;text:tr("1 骨科 / 2 心外科 / 3 妇产科 / 4 其他");size:13}
        Label{x:624;y:300;text:tr("1 男 / 2 女");size:13}
        Repeater{model:["1234567890⌫","QWERTYUIOP","ASDFGHJKL","ZXCVBNM"];Row{x:88+index*50;y:348+index*72;spacing:16
            Repeater{model:modelData.split("");Key{width:84;height:54;label:modelData;onTapped:{var v=people[focusField];people=replace(people,focusField,label==="⌫"?v.slice(0,-1):(v+label).slice(0,focusField===4?3:40))}}}
        }}
        Key{x:938;y:564;width:84;height:54;label:locale==="en"?"Clear":"清空";onTapped:people=replace(people,focusField,"")}
        Key{x:1038;y:564;width:134;height:54;label:tr("确认");tone:"primary";onTapped:toast("本次设置已保留")}
    }
    Item{visible:page==="time";anchors.fill:parent
        Label{x:53;y:205;text:tr("选择时间字段，然后使用箭头调整")}
        Repeater{model:["年","月","日","时","分","秒"];Key{x:54+index%3*272;y:283+Math.floor(index/3)*134;width:220;height:80;label:clockValues[index]+"   "+tr(modelData);selected:clockField===index;onTapped:clockField=index}}
        Repeater{model:2;Key{x:880;y:240+index*146;width:348;height:126;symbol:index?"down":"up";onTapped:tickClock(index?-1:1)}}
        Key{x:880;y:540;width:348;height:64;label:tr("确认");tone:"primary";onTapped:toast("本次设置已保留")}
    }
    Item{visible:page==="trend";anchors.fill:parent
        Key{x:1092;y:152;width:156;height:46;symbol:"print";horizontal:true;label:tr("打印");onTapped:record("printRecord")}
        Panel{x:32;y:215;width:1216;height:353
            Row{x:20;y:10;Repeater{model:["日期/时间","事件","运行概况"];Label{width:index===0?330:index===1?235:590;height:40;text:tr(modelData);font.bold:true}}}
            Repeater{model:events.length?events.slice(recordOffset*5,recordOffset*5+5):[{time:"— —",name:"开机",detail:tr("患者病历号")+"   "+display(people[0])},{time:"— —",name:"进血",detail:tr("总进血量")+"   — —"},{time:"— —",name:"清洗",detail:tr("总清洗量")+"   — —"},{time:"— —",name:"回收",detail:tr("总回收量")+"   — —"},{time:"— —",name:"回收",detail:tr("总回收量")+"   — —"}];Item{x:18;y:55+index*58;width:1180;height:56
                Rectangle{width:parent.width;height:1;color:"#c3d3e1"}
                Row{Label{width:330;height:55;text:modelData.time}Label{width:235;height:55;text:tr(modelData.name)}Label{width:600;height:55;text:tr(modelData.detail)}}
            }}
        }
        Key{x:118;y:598;width:160;height:48;label:tr("上一页");enabled:recordOffset>0;onTapped:recordOffset--}
        Label{x:595;y:604;text:(recordOffset+1)+" / "+Math.max(1,Math.ceil(events.length/5))}
        Key{x:1006;y:598;width:160;height:48;label:tr("下一页");enabled:(recordOffset+1)*5<events.length;onTapped:recordOffset++}
    }
}
