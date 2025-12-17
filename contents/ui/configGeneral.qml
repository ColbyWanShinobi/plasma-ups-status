import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configGeneral

    property alias cfg_panelIcon: iconComboBox.currentValue
    property alias cfg_displayField: displayFieldComboBox.currentValue
    property alias cfg_refreshInterval: refreshIntervalSpinBox.value
    property alias cfg_pwrstatPath: pwrstatPathField.text

    Kirigami.FormLayout {
        anchors.fill: parent

        // Icon selection
        RowLayout {
            Kirigami.FormData.label: "Panel Icon:"
            spacing: Kirigami.Units.smallSpacing

            QQC2.ComboBox {
                id: iconComboBox
                Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                model: [
                    { text: "🔋 Battery", value: "🔋" },
                    { text: "⚡ Lightning", value: "⚡" },
                    { text: "🔌 Plug", value: "🔌" },
                    { text: "🪫 Low Battery", value: "🪫" },
                    { text: "🔆 Brightness", value: "🔆" }
                ]
                textRole: "text"
                valueRole: "value"

                Component.onCompleted: {
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === cfg_panelIcon) {
                            currentIndex = i
                            break
                        }
                    }
                }
            }

            QQC2.Label {
                text: "Choose an icon for the panel"
                color: Kirigami.Theme.disabledTextColor
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            }
        }

        // Display field selection
        RowLayout {
            Kirigami.FormData.label: "Display Field:"
            spacing: Kirigami.Units.smallSpacing

            QQC2.ComboBox {
                id: displayFieldComboBox
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                model: [
                    "State",
                    "Battery Capacity",
                    "Remaining Runtime",
                    "Load",
                    "Load (Watt)",
                    "Line Interaction",
                    "Test Result",
                    "Last Power Event"
                ]

                Component.onCompleted: {
                    currentIndex = model.indexOf(cfg_displayField)
                    if (currentIndex === -1) {
                        currentIndex = 1 // Default to Battery Capacity
                    }
                }
            }

            QQC2.Label {
                text: "Field to display in the panel"
                color: Kirigami.Theme.disabledTextColor
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            }
        }

        // Refresh interval
        RowLayout {
            Kirigami.FormData.label: "Refresh Interval:"
            spacing: Kirigami.Units.smallSpacing

            QQC2.SpinBox {
                id: refreshIntervalSpinBox
                from: 5
                to: 300
                stepSize: 5
                value: 30

                textFromValue: function(value, locale) {
                    return value + " seconds"
                }

                valueFromText: function(text, locale) {
                    return parseInt(text)
                }
            }

            QQC2.Label {
                text: "How often to update UPS status"
                color: Kirigami.Theme.disabledTextColor
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            }
        }

        // pwrstat path (optional)
        RowLayout {
            Kirigami.FormData.label: "pwrstat Path:"
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: pwrstatPathField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 20
                placeholderText: "Auto-detect (leave empty)"
            }

            QQC2.Label {
                text: "Custom path (optional)"
                color: Kirigami.Theme.disabledTextColor
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            }
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        // Help text
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            type: Kirigami.MessageType.Information
            text: "You can also click on any field in the popup to set it as the display field."
            visible: true
        }

        // Requirements section
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Requirements"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: "This widget requires:"
                font.weight: Font.DemiBold
            }

            QQC2.Label {
                text: "1. CyberPower pwrstat utility installed"
                leftPadding: Kirigami.Units.largeSpacing
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: "2. Sudo access configured (see README for instructions)"
                leftPadding: Kirigami.Units.largeSpacing
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: "Widget auto-detects pwrstat in: /usr/local/bin, /usr/bin, /usr/sbin"
                leftPadding: Kirigami.Units.largeSpacing
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                color: Kirigami.Theme.disabledTextColor
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: "Configure sudoers for the detected path (see README)"
                leftPadding: Kirigami.Units.largeSpacing
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                color: Kirigami.Theme.disabledTextColor
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }
}
