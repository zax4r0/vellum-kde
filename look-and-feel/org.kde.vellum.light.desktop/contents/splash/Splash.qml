import QtQuick 2.15

Rectangle {
    id: root
    color: "#f4f7fb"

    property int stage

    Column {
        anchors.centerIn: parent
        spacing: 22

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 56
            height: 56
            radius: 16
            color: "#dee4ee"
            border.width: 1
            border.color: Qt.rgba(31/255, 36/255, 43/255, 0.12)

            Rectangle {
                anchors.centerIn: parent
                width: 24
                height: 24
                radius: 12
                color: "transparent"
                border.width: 2.5
                border.color: "#3d89e5"
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 140
            height: 4
            radius: 2
            color: Qt.rgba(31/255, 36/255, 43/255, 0.12)

            Rectangle {
                height: parent.height
                radius: 2
                color: "#3d89e5"
                width: parent.width * Math.min(1.0, Math.max(0.15, root.stage / 6.0))
                Behavior on width {
                    NumberAnimation { duration: 220; easing.type: Easing.OutQuint }
                }
            }
        }
    }
}
