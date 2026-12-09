import QtQuick 2.12
Item {
    Panel{x:32;y:162;width:234;height:132
        Label{x:20;y:15;text:tr("运行状态");size:16;color:"#526c80"}
        Label{x:20;y:42;text:tr(paused?"暂停中":stage);size:35;font.bold:true}
        Label{x:20;y:95;text:"●   "+tr(paused?"按继续取消暂停":stage==="待机"?"等待操作":stage==="停止"?"操作已停止":"运行中");size:15;color:"#466d86"}
    }
    Panel{x:32;y:318;width:234;height:330
        Label{x:20;y:20;text:tr("本次运行");size:19;font.bold:true}
        Repeater{model:["当前模式","离心杯型号","处理杯数"];Item{x:20;y:67+index*69
            Label{text:tr(modelData);size:15;color:"#526c80"}
            Label{y:24;text:[tr(d.modes[mode].name)+" "+(locale==="en"?"":"模式"),cup+" mL","— —"][index];size:21;font.bold:true}
        }}
        Label{x:20;y:276;width:195;height:44;text:alarm?tr("报警")+" · "+alarms.length:tr(paused?"暂停中":stage==="待机"?"等待设备状态同步":stage);size:15}
    }
    Panel{x:290;y:162;width:958;height:486
        readonly property int vesselIndex:stage==="进血"||stage==="回血"?0:stage==="清洗"?1:stage==="清空"||stage==="浓缩"?2:-1
        id:panel
        Canvas{
            id:pipes;anchors.fill:parent;property real phase:0
            NumberAnimation on phase{from:0;to:24;duration:620;loops:Animation.Infinite;running:panel.vesselIndex>=0;paused:app.paused}
            onPhaseChanged:requestPaint()
            Connections{target:app;onStageChanged:pipes.requestPaint();onCupChanged:pipes.requestPaint()}
            onPaint:{
                var g=getContext("2d");g.clearRect(0,0,width,height);
                var k=panel.vesselIndex;if(k<0)return
                var inletX=bowl.x+bowl.width*bowl.inlet.x,inletY=bowl.y+bowl.height*bowl.inlet.y
                var outletX=bowl.x+bowl.width*bowl.outlet.x,outletY=bowl.y+bowl.height*bowl.outlet.y
                var startX=30+317*k+28,dir=startX<inletX-24?1:-1
                var draw=function(waste){
                    g.beginPath()
                    if(waste){g.moveTo(outletX,outletY);g.lineTo(579,outletY);g.quadraticCurveTo(592,outletY,592,outletY+13);g.lineTo(592,384);g.quadraticCurveTo(592,397,605,397);g.lineTo(620,397)}
                    else{g.moveTo(startX,142);g.lineTo(startX,196);g.quadraticCurveTo(startX,214,startX+18*dir,214);g.lineTo(inletX-24-18*dir,214);g.quadraticCurveTo(inletX-24,214,inletX-24,232);g.lineTo(inletX-24,inletY-9);g.quadraticCurveTo(inletX-24,inletY,inletX-15,inletY);g.lineTo(inletX,inletY)}
                    g.lineCap="round";g.lineWidth=8;g.strokeStyle="#bbcbd6";g.stroke()
                    g.lineWidth=4;g.strokeStyle=waste?"#608ba7":["#d5ad50","#45a48e","#d56a7d"][k];g.stroke()
                }
                draw(false)
                var waste=stage==="进血"||stage==="清洗"||stage==="浓缩";if(waste)draw(true)
                // Interpolate along the same two center lines to show flow direction.
                function markers(points,reverse){
                    var at=(reverse?24-phase:phase)%24
                    for(var j=1;j<points.length;j++){
                        var p=points[j-1],q=points[j],dx=q[0]-p[0],dy=q[1]-p[1],len=Math.sqrt(dx*dx+dy*dy)
                        if(!len)continue
                        while(at<len){g.beginPath();g.fillStyle="#f4fbff";g.arc(p[0]+dx*at/len,p[1]+dy*at/len,1.7,0,Math.PI*2);g.fill();at+=24}at-=len
                    }
                }
                markers([[startX,142],[startX,196],[startX+5*dir,209],[startX+18*dir,214],[inletX-24-18*dir,214],[inletX-24-5*dir,219],[inletX-24,232],[inletX-24,inletY-9],[inletX-20,inletY-2],[inletX,inletY]],stage==="回血"||stage==="清空")
                if(waste)markers([[outletX,outletY],[579,outletY],[589,outletY+4],[592,outletY+13],[592,384],[596,394],[605,397],[620,397]],false)
            }
        }
        Repeater{model:["进血量","清洗量","清空量"];Item{x:30+index*317;y:47;width:275;height:96
            Vessel{width:56;height:95;liquid:["#e0b552","#55af94","#dc7785"][index]}
            Label{x:72;y:8;text:tr(modelData)+"   mL";size:19;font.bold:true}
            Label{x:72;y:48;text:display(readings[["feed","wash","empty"][index]]);size:32;font.bold:true}
        }}
        Image {
            id: bowl; objectName:"centrifuge-cup"
            x:394; y:278; width:195; height:195
            // Connector centers in normalized coordinates of each square product image.
            readonly property point inlet: cup === 125 ? Qt.point(154/470,30/470) : Qt.point(209/626,34/626)
            readonly property point outlet: cup === 125 ? Qt.point(317/470,76/470) : Qt.point(416/626,102/626)
            source: cup === 125 ? "../assets/centrifuge-cup-125.png" : "../assets/centrifuge-cup.webp"
            fillMode: Image.PreserveAspectFit
        }
        Rectangle{x:bowl.x+51;y:bowl.y+121;width:92;height:29;radius:14;color:"transparent";border.color:"#c57688";border.width:2;visible:["浓缩","回血","预充"].indexOf(stage)>=0
            SequentialAnimation on opacity{running:parent.visible;paused:app.paused;loops:Animation.Infinite;NumberAnimation{to:.2;duration:500}NumberAnimation{to:.8;duration:500}}}
        Label{x:114;y:348;text:tr("蠕动泵速")+"   mL/min";font.bold:true;size:17}
        Label{x:114;y:395;text:display(readings.speed);size:32;font.bold:true}
        Repeater{model:2;Key{x:315;y:328+index*64;width:66;height:54;symbol:index?"down":"up";actionName:index?"speed-down":"speed-up";onTapped:toast("设备尚未提供数值范围")}}
        Vessel{x:620;y:363;width:43;height:69;liquid:"#688da7"}
        Label{x:679;y:365;text:tr("废液量")+"   mL";size:18;font.bold:true}
        Label{x:679;y:397;text:display(readings.waste);size:29;font.bold:true}
        Label{x:20;y:450;width:600;height:28;size:15;text:"●  "+tr(paused?"管路运行已暂停":stage==="浓缩"?"清空端 → 离心杯 · 离心杯 → 废液端":stage==="回血"?"离心杯 → 进血端":panel.vesselIndex>=0?stage:"管路就绪状态等待设备读取")}
    }
}
