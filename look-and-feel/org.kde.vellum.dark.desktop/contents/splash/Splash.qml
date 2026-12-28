import QtQuick 2.15

Rectangle {
    id: root
    color: "#1a1e23"

    property int stage

    Column {
        anchors.centerIn: parent
        spacing: 22

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 56
            height: 56
            radius: 16
            color: "#1f262f"
            border.width: 1
            border.color: Qt.rgba(238/255, 242/255, 247/255, 0.14)

            Rectangle {
                anchors.centerIn: parent
                width: 24
                height: 24
                radius: 12
                color: "transparent"
                border.width: 2.5
                border.color: "#4c9aeb"
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 140
            height: 4
            radius: 2
            color: Qt.rgba(238/255, 242/255, 247/255, 0.14)

            Rectangle {
                height: parent.height
                radius: 2
                color: "#4c9aeb"
                width: parent.width * Math.min(1.0, Math.max(0.15, root.stage / 6.0))
                Behavior on width {
                    NumberAnimation { duration: 220; easing.type: Easing.OutQuint }
                }
            }
        }
    }
}
