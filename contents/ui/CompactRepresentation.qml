import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

Item {
    id: compact

    Layout.minimumWidth: contentRow.implicitWidth
    Layout.minimumHeight: contentRow.implicitHeight
    Layout.preferredWidth: contentRow.implicitWidth
    Layout.preferredHeight: contentRow.implicitHeight

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        RowLayout {
            id: contentRow
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            // Icon
            Text {
                id: iconLabel
                text: root.panelIcon
                font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 1.5
                color: root.hasError ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }

            // Display text
            Text {
                id: displayLabel
                text: root.displayText
                font.pixelSize: Kirigami.Theme.defaultFont.pixelSize
                color: root.hasError ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    // Visual feedback on hover
    Rectangle {
        anchors.fill: parent
        color: Kirigami.Theme.highlightColor
        opacity: mouseArea.containsMouse ? 0.2 : 0
        radius: 3
        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }
    }
}
