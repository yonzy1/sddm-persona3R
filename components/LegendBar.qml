import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: legendRoot
    property real uiScale: 1.0
    property string fontFamily: "Noto Sans"
    property string actionTitle: "Enter Password & Authenticate"

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    ColumnLayout {
        id: col
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: 4 * legendRoot.uiScale

        Text {
            Layout.alignment: Qt.AlignRight
            text: legendRoot.actionTitle
            font.family: legendRoot.fontFamily
            font.pixelSize: Math.round(26 * legendRoot.uiScale)
            font.bold: true
            font.italic: true
            color: "#FFFFFF"
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(1.5, 2 * legendRoot.uiScale)
            color: "#EBF8FF"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 24 * legendRoot.uiScale

            Text {
                text: "Command"
                font.family: legendRoot.fontFamily
                font.pixelSize: Math.round(14 * legendRoot.uiScale)
                font.bold: true
                color: "#A8EEFF"
            }

            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { key: "↵", label: "Login" },
                    { key: "Tab", label: "Next" },
                    { key: "F1", label: "User" },
                    { key: "F2", label: "Session" },
                    { key: "Esc", label: "Clear" }
                ]
                delegate: Row {
                    spacing: 6 * legendRoot.uiScale
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(26 * legendRoot.uiScale, keyLbl.implicitWidth + 14 * legendRoot.uiScale)
                        height: 24 * legendRoot.uiScale
                        radius: 12 * legendRoot.uiScale
                        color: "transparent"
                        border.width: Math.max(1.5, 2 * legendRoot.uiScale)
                        border.color: "#FFFFFF"
                        Text {
                            id: keyLbl
                            anchors.centerIn: parent
                            text: modelData.key
                            font.family: legendRoot.fontFamily
                            font.pixelSize: Math.round(12 * legendRoot.uiScale)
                            font.bold: true
                            color: "#FFFFFF"
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        font.family: legendRoot.fontFamily
                        font.pixelSize: Math.round(17 * legendRoot.uiScale)
                        font.bold: true
                        font.italic: true
                        color: "#FFFFFF"
                    }
                }
            }
        }
    }
}
