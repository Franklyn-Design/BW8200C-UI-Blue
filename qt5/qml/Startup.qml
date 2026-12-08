import QtQuick 2.12
Item {
    Rectangle{anchors.fill:parent;color:"#c8e1f6"}
    Item{visible:page!=="selftest";anchors.fill:parent
        Repeater{model:3;Rectangle{property real diameter:600-index*97;x:937-diameter/2;y:344-diameter/2;width:diameter;height:diameter;radius:width/2;color:index===2?"#dbeefd":"transparent";border.color:index===2?"#83afd4":"#a8c7e0";border.width:2}}
        Image{x:72;y:54;width:260;height:66;source:"../assets/brand-logo.png";fillMode:Image.PreserveAspectFit;horizontalAlignment:Image.AlignLeft}
        Canvas{x:849;y:237;width:176;height:218;onPaint:{var p=getContext("2d");p.scale(width/128,height/160);p.strokeStyle="#2466a1";p.lineWidth=5;p.beginPath();p.moveTo(64,10);p.bezierCurveTo(52,32,21,69,21,98);p.bezierCurveTo(21,155,107,155,107,98);p.bezierCurveTo(107,69,76,32,64,10);p.stroke();p.beginPath();p.moveTo(38,99);p.quadraticCurveTo(39,119,62,125);p.stroke()}}
        Label{x:72;y:260;width:650;height:92;text:"BW–8200C";size:77;font.bold:true}
        Label{x:75;y:367;width:650;height:58;text:tr("自体血液回收机");size:38}
    }
    Item{visible:page==="selftest";anchors.fill:parent
        Label{x:62;y:55;text:tr("系统自检");size:42;font.bold:true}
        Label{x:64;y:157;text:tr(result==="pass"?"自检完成":result==="fail"?"自检失败":progress?"正在检测":"等待自检")+"   "+progress+"%";size:29}
        Rectangle{x:64;y:225;width:1148;height:16;radius:8;color:"#aec8df";Rectangle{height:16;width:parent.width*progress/100;radius:8;color:result==="fail"?"#bd405a":"#326ea3"}}
        Repeater{model:d.selfItems;Panel{x:64+(index%4)*293;y:290+Math.floor(index/4)*102;width:273;height:76;Label{anchors.centerIn:parent;text:(result==="fail"&&index===3?"×  ":progress>=(index+1)*14?"✓  ":"○  ")+tr(modelData);size:20}}}
        Label{x:64;y:538;text:tr("自检演示");color:"#516c87"}
    }
    Rectangle{y:688;width:1280;height:112;color:"#83a7c9"}
    Key{x:48;y:700;width:212;height:68;label:tr(page==="selftest"?"重新检测":"开机自检");tone:"primary";actionName:"self-start";onTapped:startSelf()}
    Label{x:352;y:698;width:560;height:76;visible:page==="recovery";text:tr("关机时间")+"    — —    "+tr("分钟")+"\n"+tr("选择跳过自检恢复上次操作");size:17}
    Key{x:1008;y:700;width:220;height:68;visible:page==="selftest"||page==="recovery";label:tr(page==="recovery"?"跳过自检":result==="pass"?"进入主界面":"跳过");actionName:"self-skip";onTapped:navigate("main")}
}
