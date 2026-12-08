import QtQuick 2.12
Item {
    id: key
    property string label: ""
    property string symbol: ""
    property string tone: "plain"
    property bool selected: false
    property bool round: false
    property bool horizontal: false
    property int textSize: 19
    property int iconSize: 26
    property string actionName: ""
    signal tapped()
    objectName: actionName
    activeFocusOnTab: enabled && visible
    Accessible.role: Accessible.Button
    Accessible.name: label || actionName
    Accessible.onPressAction: tapped()
    Keys.onSpacePressed: tapped()
    Keys.onReturnPressed: tapped()
    opacity: enabled ? 1 : .5
    readonly property bool dark: tone !== "plain" || selected || touch.pressed
    readonly property color cap: touch.pressed ? "#163a60" : tone==="danger" ? "#bf4358" : tone==="pause" ? "#efbd55" : dark ? "#20588f" : "#e3effa"
    Rectangle { anchors.fill: parent; radius: key.round ? height/2 : 12; color: key.dark ? "#204766" : "#8fa9bb" }
    Rectangle {
        x:0; y:touch.pressed?4:0; width:key.width; height:key.height-4
        radius:key.round ? height/2 : 12
        border.color:key.activeFocus?"#3388be":key.dark?"#234e70":"#afc4d4"
        gradient: Gradient {
            GradientStop { position:0; color:touch.pressed?key.cap:key.tone==="pause"?"#ffda81":key.dark?Qt.lighter(key.cap,1.30):"#ffffff" }
            GradientStop { position:1; color:key.cap }
        }
        Image {
            visible:key.symbol!==""; width:key.iconSize; height:width
            x:key.horizontal&&key.label?10:(parent.width-width)/2
            y:key.label&&!key.horizontal ? (parent.height-height-key.textSize-7)/2 : (parent.height-height)/2
            source: !visible?"":"../assets/icons/"+key.symbol+(key.dark?"-light":"")+".svg"
            fillMode:Image.PreserveAspectFit
        }
        Text {
            x:key.horizontal&&key.symbol?key.iconSize+16:5
            width:parent.width-x-5
            y:key.symbol&&!key.horizontal?(parent.height+key.iconSize-key.textSize-1)/2:0
            height:key.symbol&&!key.horizontal?key.textSize+8:parent.height
            text:key.label; color:key.tone==="pause"?"#48320c":key.dark?"white":"#1b405c"
            font.pixelSize:key.textSize; font.bold:true; minimumPixelSize:11; fontSizeMode:Text.Fit
            horizontalAlignment:Text.AlignHCenter; verticalAlignment:Text.AlignVCenter; wrapMode:Text.Wrap
        }
    }
    MouseArea { id:touch; anchors.fill:parent; onClicked:key.tapped() }
}
