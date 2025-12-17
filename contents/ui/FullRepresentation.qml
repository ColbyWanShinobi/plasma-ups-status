import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras

Item {
    id: fullRep

    Layout.minimumWidth: Kirigami.Units.gridUnit * 20
    Layout.minimumHeight: Kirigami.Units.gridUnit * 25
    Layout.preferredWidth: Kirigami.Units.gridUnit * 24
    Layout.preferredHeight: Kirigami.Units.gridUnit * 28

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        // Header
        PlasmaExtras.PlasmoidHeading {
            Layout.fillWidth: true

            RowLayout {
                anchors.fill: parent

                Kirigami.Heading {
                    level: 3
                    text: "UPS Status Information"
                    Layout.fillWidth: true
                }

                QQC2.ToolButton {
                    icon.name: "view-refresh"
                    text: "Refresh"
                    onClicked: root.fetchUPSStatus()
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: "Refresh UPS status"
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                }
            }
        }

        // Error message if present
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: root.hasError
            type: Kirigami.MessageType.Error
            text: root.statusMessage || "Unable to read UPS status. Check if pwrstat is installed and sudo is configured."
        }

        // UPS Data List
        QQC2.ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: dataListView
                clip: true
                model: ListModel {
                    id: upsFieldsModel
                }

                delegate: QQC2.ItemDelegate {
                    width: ListView.view.width
                    highlighted: root.displayField === model.field

                    contentItem: RowLayout {
                        spacing: Kirigami.Units.largeSpacing

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            QQC2.Label {
                                text: model.field
                                font.weight: Font.DemiBold
                                Layout.fillWidth: true
                            }

                            QQC2.Label {
                                text: model.value
                                color: Kirigami.Theme.disabledTextColor
                                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                                Layout.fillWidth: true
                            }
                        }

                        Kirigami.Icon {
                            source: "checkmark"
                            visible: root.displayField === model.field
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        }
                    }

                    onClicked: {
                        root.setDisplayField(model.field)
                    }

                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: "Click to show this field in the panel"
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                }

                Kirigami.PlaceholderMessage {
                    anchors.centerIn: parent
                    width: parent.width - (Kirigami.Units.largeSpacing * 4)
                    visible: dataListView.count === 0
                    text: "No UPS data available"
                    explanation: "Waiting for UPS status information..."
                    icon.name: "battery-missing"
                }
            }
        }

        // Footer with info
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true

            Kirigami.Icon {
                source: "help-about"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }

            QQC2.Label {
                text: "Refreshes every " + root.refreshInterval + " seconds"
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                color: Kirigami.Theme.disabledTextColor
                Layout.fillWidth: true
            }
        }
    }

    // Update the list model when UPS data changes
    Connections {
        target: root
        function onUpsDataChanged() {
            updateListModel()
        }
    }

    Component.onCompleted: {
        updateListModel()
    }

    function updateListModel() {
        upsFieldsModel.clear()

        // Define the display order of fields
        var orderedFields = [
            "Model Name",
            "Firmware Number",
            "State",
            "Battery Capacity",
            "Remaining Runtime",
            "Load",
            "Load (Watt)",
            "Line Interaction",
            "Test Result",
            "Last Power Event",
            "Utility Voltage",
            "Output Voltage"
        ]

        for (var i = 0; i < orderedFields.length; i++) {
            var field = orderedFields[i]
            var value = root.upsData[field]

            if (value !== undefined && value !== null && value !== "") {
                upsFieldsModel.append({
                    "field": field,
                    "value": value
                })
            }
        }
    }
}
