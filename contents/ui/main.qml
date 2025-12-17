import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    // Properties for UPS status
    property var upsData: ({})
    property string displayText: "Loading..."
    property string statusMessage: ""
    property bool hasError: false

    // Configuration properties (defaults)
    property string panelIcon: plasmoid.configuration.panelIcon || "🔋"
    property string displayField: plasmoid.configuration.displayField || "Battery Capacity"
    property int refreshInterval: plasmoid.configuration.refreshInterval || 30
    property string pwrstatPath: plasmoid.configuration.pwrstatPath || ""

    // Available icons
    property var availableIcons: ["🔋", "⚡", "🔌", "🪫", "🔆"]

    // Available display fields
    property var availableFields: [
        "State",
        "Battery Capacity",
        "Remaining Runtime",
        "Load",
        "Load (Watt)",
        "Line Interaction",
        "Test Result",
        "Last Power Event"
    ]

    // Timer for periodic updates
    Timer {
        id: refreshTimer
        interval: root.refreshInterval * 1000
        running: true
        repeat: true
        onTriggered: fetchUPSStatus()
    }

    // Watch for configuration changes
    onRefreshIntervalChanged: {
        refreshTimer.interval = refreshInterval * 1000
    }

    // Initialize on component completion
    Component.onCompleted: {
        fetchUPSStatus()
    }

    // Compact representation (shown in panel)
    compactRepresentation: CompactRepresentation {}

    // Full representation (popup)
    fullRepresentation: FullRepresentation {}

    // Tooltip
    toolTipMainText: "UPS Status"
    toolTipSubText: displayText

    // Data source for running subprocess
    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            var exitCode = data["exit code"]
            var stdout = data["stdout"]
            var stderr = data["stderr"]

            disconnectSource(sourceName)

            if (exitCode === 0) {
                parseUPSStatus(stdout)
                hasError = false
            } else {
                console.error("pwrstat command failed:", stderr)
                hasError = true
                statusMessage = "Error: Unable to read UPS status"
                displayText = "Error"
            }
        }

        onSourceAdded: function(source) {
            // Nothing needed here
        }
    }

    // Function to fetch UPS status
    function fetchUPSStatus() {
        var cmd

        if (pwrstatPath && pwrstatPath !== "") {
            // Use configured path
            cmd = "sudo '" + pwrstatPath + "' -status"
        } else {
            // Try common locations automatically
            cmd = "bash -c 'for p in /usr/local/bin/pwrstat /usr/bin/pwrstat /usr/sbin/pwrstat; do if [ -x \"$p\" ]; then sudo \"$p\" -status; exit $?; fi; done; exit 1'"
        }

        executable.connectSource(cmd)
    }

    // Function to parse UPS status output
    function parseUPSStatus(output) {
        var data = {}
        var lines = output.split('\n')

        // Regex patterns for parsing
        var patterns = {
            "Model Name": /Model Name\.*\s+(.+)/,
            "Firmware Number": /Firmware Number\.*\s+(.+)/,
            "State": /State\.*\s+(.+)/,
            "Battery Capacity": /Battery Capacity\.*\s+(.+)/,
            "Remaining Runtime": /Remaining Runtime\.*\s+(.+)/,
            "Load": /Load\.*\s+(.+)/,
            "Line Interaction": /Line Interaction\.*\s+(.+)/,
            "Test Result": /Test Result\.*\s+(.+)/,
            "Last Power Event": /Last Power Event\.*\s+(.+)/,
            "Utility Voltage": /Utility Voltage\.*\s+(.+)/,
            "Output Voltage": /Output Voltage\.*\s+(.+)/
        }

        // Parse each line
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]

            for (var field in patterns) {
                var match = line.match(patterns[field])
                if (match && match[1]) {
                    var value = match[1].trim()

                    // Special handling for different fields
                    if (field === "Battery Capacity") {
                        value = value.replace(/\s+%/, '%')
                    } else if (field === "Remaining Runtime") {
                        value = value.replace(/min\./g, 'm').replace(/sec\./g, 's')
                    } else if (field === "Load") {
                        // Extract wattage if present
                        var wattMatch = value.match(/(\d+)\s*Watt/)
                        if (wattMatch) {
                            data["Load (Watt)"] = wattMatch[1] + " W"
                        }
                    }

                    data[field] = value
                }
            }
        }

        upsData = data
        updateDisplayText()
    }

    // Function to update the display text based on selected field
    function updateDisplayText() {
        if (hasError) {
            displayText = "Error"
            return
        }

        if (upsData[displayField]) {
            displayText = upsData[displayField]
        } else if (displayField === "Load (Watt)" && upsData["Load (Watt)"]) {
            displayText = upsData["Load (Watt)"]
        } else {
            displayText = "N/A"
        }
    }

    // Function to set display field (called from full representation)
    function setDisplayField(field) {
        plasmoid.configuration.displayField = field
        displayField = field
        updateDisplayText()
    }

    // Plasmoid properties
    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground
}
