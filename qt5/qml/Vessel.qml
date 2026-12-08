import QtQuick 2.12
Rectangle {
    id:glass;property color liquid:"#e0b552"
    radius:width*.24;border.color:"#8ca9bc";border.width:2
    gradient:Gradient{GradientStop{position:0;color:"#dce7ef"}GradientStop{position:.09;color:"#fafdff"}GradientStop{position:.85;color:"#f1f6fa"}GradientStop{position:1;color:"#c0d2df"}}
    Rectangle{x:5;width:parent.width-10;height:parent.height*.48;y:parent.height-height-5;radius:width*.16;color:glass.liquid;opacity:.88}
    Rectangle{x:8;y:5;width:6;height:parent.height-13;radius:3;color:"#8cffffff"}
    Repeater{model:3;Rectangle{x:parent.width-15;y:13+index*10;width:9;height:1;color:"#9cb6c6"}}
}
