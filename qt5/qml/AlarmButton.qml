import QtQuick 2.12

Item {
    id: control
    signal tapped()
    property string accessibleLabel
    objectName: "alarm-open"
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: accessibleLabel
    Accessible.onPressAction: activate()

    // Keep a quick tap visible before navigating away from the button.
    property bool down: false
    property real depth: down ? 1 : 0
    Behavior on depth { NumberAnimation { duration: control.down ? 55 : 105; easing.type: Easing.OutCubic } }
    function activate() {
        if (!releaseFeedback.running && visible && enabled) {
            down = true
            releaseFeedback.start()
        }
    }
    function cancelFeedback() {
        releaseFeedback.stop()
        down = false
    }
    onVisibleChanged: if (!visible) cancelFeedback()
    onEnabledChanged: if (!enabled) cancelFeedback()

    SequentialAnimation {
        id: releaseFeedback
        PauseAnimation { duration: 85 }
        ScriptAction { script: control.down = false }
        PauseAnimation { duration: 110 }
        ScriptAction { script: control.tapped() }
    }
    Keys.onPressed: {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true
            if (!event.isAutoRepeat && !releaseFeedback.running) down = true
        }
    }
    Keys.onReleased: {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true
            if (!event.isAutoRepeat && down) activate()
        }
    }
    Rectangle {
        anchors.fill: parent; radius: width/2; color: "#839db3"
    }
    Rectangle {
        x:0; y:5*control.depth; width:parent.width; height:parent.height-5; radius:height/2
        gradient: Gradient {
            GradientStop { position:0; color:control.down ? "#a2bfd6" : "#ffffff" }
            GradientStop { position:1; color:control.down ? "#d0e2ee" : "#e3effa" }
        }
        border.color:control.activeFocus ? "#2c709f" : "#99b5cb"
        Image {
            width:36; height:36; anchors.centerIn:parent
            scale:1-.1*control.depth
            source:"../assets/icons/alarm-crossed.svg"
        }
    }
    MouseArea {
        anchors.fill:parent
        onPressed: if (!releaseFeedback.running) control.down = true
        onReleased: if (!containsMouse && !releaseFeedback.running) control.down = false
        onClicked:control.activate()
        onCanceled: if (!releaseFeedback.running) control.down = false
    }
}
