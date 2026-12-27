import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    readonly property string uiFont: Kirigami.Theme.defaultFont.family
    readonly property string ctlBin: "monitor-ctl"

    // Neutral macOS Graphite palette (matches MacStats Monitor)
    readonly property color colText: "#F5F5F7"
    readonly property color colLabel: "#98989D"
    readonly property color colMuted: "#78787E"
    readonly property color colCardBg: Qt.rgba(1, 1, 1, 0.045)
    readonly property color colCardBorder: Qt.rgba(1, 1, 1, 0.085)
    readonly property color colBtnBg: Qt.rgba(1, 1, 1, 0.06)
    readonly property color colBtnHover: Qt.rgba(1, 1, 1, 0.12)
    readonly property color colAccent: "#8E8E93"

    property int brightnessVal: 20
    property int contrastVal: 60
    property int sharpnessVal: 60
    property string activeInput: "dp"
    property string activeTone: "quente"
    property string activePreset: ""
    property bool autoSwitchEnabled: false
    property bool usbPresent: false
    property string usbName: ""
    property string usbId: ""
    property bool autoBtEnabled: false
    property bool btConnected: false
    property string btName: ""
    property string btId: ""
    property bool busy: false
    property bool syncingSliders: false

    Plasma5Support.DataSource {
        id: execSrc
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            var stdout = (data["stdout"] || "").trim();
            var exitCode = data["exit code"];
            disconnectSource(sourceName);
            root.busy = false;

            if (sourceName.indexOf("status --json") >= 0 && exitCode === 0 && stdout.length > 0) {
                try {
                    var st = JSON.parse(stdout);
                    root.syncingSliders = true;
                    if (st.brightness !== null && st.brightness !== undefined) {
                        root.brightnessVal = Number(st.brightness);
                    }
                    if (st.contrast !== null && st.contrast !== undefined) {
                        root.contrastVal = Number(st.contrast);
                    }
                    if (st.sharpness !== null && st.sharpness !== undefined) {
                        root.sharpnessVal = Number(st.sharpness);
                    }
                    if (st.input) {
                        root.activeInput = st.input;
                    }
                    if (st.tone) {
                        root.activeTone = st.tone;
                    }
                    if (st.auto_switch_enabled !== undefined) {
                        root.autoSwitchEnabled = Boolean(st.auto_switch_enabled);
                    }
                    if (st.auto_switch_usb_present !== undefined) {
                        root.usbPresent = Boolean(st.auto_switch_usb_present);
                    }
                    if (st.auto_switch_usb_name !== undefined) {
                        root.usbName = String(st.auto_switch_usb_name);
                    }
                    if (st.auto_switch_usb_id !== undefined) {
                        root.usbId = String(st.auto_switch_usb_id);
                    }
                    if (st.auto_bt_enabled !== undefined) {
                        root.autoBtEnabled = Boolean(st.auto_bt_enabled);
                    }
                    if (st.auto_bt_connected !== undefined) {
                        root.btConnected = Boolean(st.auto_bt_connected);
                    }
                    if (st.auto_bt_device_name !== undefined) {
                        root.btName = String(st.auto_bt_device_name);
                    }
                    if (st.auto_bt_device_id !== undefined) {
                        root.btId = String(st.auto_bt_device_id);
                    }
                    root.syncingSliders = false;
                } catch (e) {
                    root.syncingSliders = false;
                }
            } else if ((sourceName.indexOf("auto-switch ") >= 0 || sourceName.indexOf("auto-bt ") >= 0) && exitCode === 0 && stdout.length > 0) {
                try {
                    var asw = JSON.parse(stdout);
                    if (asw.auto_switch_enabled !== undefined) {
                        root.autoSwitchEnabled = Boolean(asw.auto_switch_enabled);
                    }
                    if (asw.auto_switch_usb_present !== undefined) {
                        root.usbPresent = Boolean(asw.auto_switch_usb_present);
                    }
                    if (asw.auto_switch_usb_name !== undefined) {
                        root.usbName = String(asw.auto_switch_usb_name);
                    }
                    if (asw.auto_switch_usb_id !== undefined) {
                        root.usbId = String(asw.auto_switch_usb_id);
                    }
                    if (asw.auto_bt_enabled !== undefined) {
                        root.autoBtEnabled = Boolean(asw.auto_bt_enabled);
                    }
                    if (asw.auto_bt_connected !== undefined) {
                        root.btConnected = Boolean(asw.auto_bt_connected);
                    }
                    if (asw.auto_bt_device_name !== undefined) {
                        root.btName = String(asw.auto_bt_device_name);
                    }
                    if (asw.auto_bt_device_id !== undefined) {
                        root.btId = String(asw.auto_bt_device_id);
                    }
                } catch (e) {}
            } else if (sourceName.indexOf("preset ") >= 0 && exitCode === 0) {
                refreshTimer.restart();
            }
        }
    }

    function runCtl(args) {
        root.busy = true;
        execSrc.connectSource(root.ctlBin + " " + args);
    }

    function refreshStatus() {
        runCtl("status --json");
    }

    onExpandedChanged: {
        if (root.expanded) {
            refreshStatus();
        }
    }

    Timer {
        id: refreshTimer
        interval: 450
        repeat: false
        onTriggered: root.refreshStatus()
    }

    Timer {
        id: brightnessDebounce
        interval: 220
        repeat: false
        onTriggered: root.runCtl("brightness " + root.brightnessVal)
    }

    Timer {
        id: contrastDebounce
        interval: 220
        repeat: false
        onTriggered: root.runCtl("contrast " + root.contrastVal)
    }

    Timer {
        id: sharpnessDebounce
        interval: 220
        repeat: false
        onTriggered: root.runCtl("sharpness " + root.sharpnessVal)
    }

    component SectionCard: Rectangle {
        id: card
        property string heading: ""
        default property alias content: cardCol.data

        Layout.fillWidth: true
        implicitHeight: cardCol.implicitHeight + 16
        radius: 9
        color: root.colCardBg
        border.width: 1
        border.color: root.colCardBorder

        ColumnLayout {
            id: cardCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 6

            QQC2.Label {
                visible: card.heading.length > 0
                text: card.heading
                color: root.colLabel
                font.family: root.uiFont
                font.pixelSize: 10
                font.weight: Font.DemiBold
                font.letterSpacing: 0.6
                Layout.leftMargin: 2
            }
        }
    }

    component PillButton: Rectangle {
        id: pbtn
        property string label: ""
        property string sublabel: ""
        property bool active: false
        signal clicked()

        Layout.fillWidth: true
        implicitHeight: sublabel.length > 0 ? 40 : 28
        radius: 7
        color: active ? root.colAccent : (btnMouse.containsMouse ? root.colBtnHover : root.colBtnBg)
        border.width: 1
        border.color: active ? root.colAccent : root.colCardBorder

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pbtn.clicked()
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 1
            QQC2.Label {
                Layout.alignment: Qt.AlignHCenter
                text: pbtn.label
                color: pbtn.active ? "#1C1C1E" : root.colText
                font.family: root.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
            }
            QQC2.Label {
                visible: pbtn.sublabel.length > 0
                Layout.alignment: Qt.AlignHCenter
                text: pbtn.sublabel
                color: pbtn.active ? "#2C2C2E" : root.colMuted
                font.family: root.uiFont
                font.pixelSize: 10
            }
        }
    }

    // === TOP BAR ICON ===
    compactRepresentation: Rectangle {
        Layout.minimumWidth: 26
        Layout.preferredWidth: 26
        Layout.maximumWidth: 26
        Layout.fillHeight: true
        radius: 5
        color: barMouse.containsMouse || root.expanded ? Qt.rgba(1, 1, 1, 0.10) : "transparent"

        MouseArea {
            id: barMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }

        Kirigami.Icon {
            anchors.centerIn: parent
            source: "video-display-symbolic"
            implicitWidth: 16
            implicitHeight: 16
            color: root.colText
        }
    }

    // === CONTROL HUB POPOVER ===
    fullRepresentation: Item {
        Layout.minimumWidth: 335
        Layout.preferredWidth: 345
        Layout.maximumWidth: 365
        Layout.minimumHeight: mainCol.implicitHeight + 24
        Layout.preferredHeight: mainCol.implicitHeight + 24

        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 8

            // Header
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 2
                Layout.rightMargin: 2

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    QQC2.Label {
                        text: "Odyssey G5 Control"
                        color: root.colText
                        font.family: root.uiFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }
                    QQC2.Label {
                        text: "Samsung LC34G55T • 3440×1440 @ 165 Hz"
                        color: root.colMuted
                        font.family: root.uiFont
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 26
                    radius: 6
                    color: refMouse.containsMouse ? root.colBtnHover : root.colBtnBg
                    border.width: 1
                    border.color: root.colCardBorder

                    MouseArea {
                        id: refMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.refreshStatus()
                    }

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: "view-refresh-symbolic"
                        implicitWidth: 14
                        implicitHeight: 14
                        color: root.colText
                    }
                }
            }

            // Input Source Switcher
            SectionCard {
                heading: "ENTRADA DE VÍDEO"

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    PillButton {
                        label: "PC (DisplayPort)"
                        sublabel: "0x09"
                        active: root.activeInput === "dp"
                        onClicked: {
                            root.activeInput = "dp";
                            root.runCtl("input dp");
                        }
                    }

                    PillButton {
                        label: "Mac (HDMI)"
                        sublabel: "0x06 • Super+Alt+D"
                        active: root.activeInput === "hdmi"
                        onClicked: {
                            root.activeInput = "hdmi";
                            root.runCtl("input hdmi");
                        }
                    }
                }

                Rectangle {
                    visible: root.usbId.length > 0 || root.btId.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: 2
                    implicitHeight: 1
                    color: root.colCardBorder
                }

                // Auto-Switch USB Toggle (pauses easily for PBP / Split Screen)
                Rectangle {
                    visible: root.usbId.length > 0
                    Layout.fillWidth: true
                    implicitHeight: 36
                    radius: 7
                    color: autoSwitchMouse.containsMouse ? root.colBtnHover : "transparent"

                    MouseArea {
                        id: autoSwitchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var next = !root.autoSwitchEnabled;
                            root.autoSwitchEnabled = next;
                            root.runCtl("auto-switch " + (next ? "on" : "off") + " --json");
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        spacing: 8

                        Rectangle {
                            implicitWidth: 7
                            implicitHeight: 7
                            radius: 4
                            color: root.usbPresent ? "#D1D1D6" : "#525257"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            QQC2.Label {
                                text: "Auto-Switch USB"
                                color: root.colText
                                font.family: root.uiFont
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                            QQC2.Label {
                                text: root.autoSwitchEnabled
                                    ? (root.usbName + (root.usbPresent ? " • No PC" : " • No Mac"))
                                    : "Pausado (livre para tela dividida / PBP)"
                                color: root.colMuted
                                font.family: root.uiFont
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        // Neutral macOS Graphite toggle switch
                        Rectangle {
                            implicitWidth: 34
                            implicitHeight: 18
                            radius: 9
                            color: root.autoSwitchEnabled ? root.colAccent : Qt.rgba(1, 1, 1, 0.14)
                            border.width: 1
                            border.color: root.autoSwitchEnabled ? root.colAccent : root.colCardBorder

                            Behavior on color { ColorAnimation { duration: 140 } }

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                anchors.verticalCenter: parent.verticalCenter
                                x: root.autoSwitchEnabled ? (parent.width - width - 2) : 2
                                color: root.autoSwitchEnabled ? "#1C1C1E" : "#C7C7CC"

                                Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }

                // Auto-Switch Bluetooth Toggle (pulls DP when BT1 keyboard connects)
                Rectangle {
                    visible: root.btId.length > 0
                    Layout.fillWidth: true
                    implicitHeight: 36
                    radius: 7
                    color: autoBtMouse.containsMouse ? root.colBtnHover : "transparent"

                    MouseArea {
                        id: autoBtMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var next = !root.autoBtEnabled;
                            root.autoBtEnabled = next;
                            root.runCtl("auto-bt " + (next ? "on" : "off") + " --json");
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        spacing: 8

                        Rectangle {
                            implicitWidth: 7
                            implicitHeight: 7
                            radius: 4
                            color: root.btConnected ? "#D1D1D6" : "#525257"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            QQC2.Label {
                                text: "Auto-Switch Bluetooth"
                                color: root.colText
                                font.family: root.uiFont
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                            QQC2.Label {
                                text: root.autoBtEnabled
                                    ? (root.btName + (root.btConnected ? " • Conectado (BT1)" : " • Aguardando BT1"))
                                    : "Pausado (livre para tela dividida / PBP)"
                                color: root.colMuted
                                font.family: root.uiFont
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Rectangle {
                            implicitWidth: 34
                            implicitHeight: 18
                            radius: 9
                            color: root.autoBtEnabled ? root.colAccent : Qt.rgba(1, 1, 1, 0.14)
                            border.width: 1
                            border.color: root.autoBtEnabled ? root.colAccent : root.colCardBorder

                            Behavior on color { ColorAnimation { duration: 140 } }

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                anchors.verticalCenter: parent.verticalCenter
                                x: root.autoBtEnabled ? (parent.width - width - 2) : 2
                                color: root.autoBtEnabled ? "#1C1C1E" : "#C7C7CC"

                                Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }
            }

            // Image Sliders (Brightness, Contrast, Sharpness)
            SectionCard {
                heading: "IMAGEM"

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        QQC2.Label {
                            text: "Brilho"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        QQC2.Label {
                            text: root.brightnessVal + "%"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                        }
                    }

                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        stepSize: 1
                        value: root.brightnessVal
                        onMoved: {
                            root.brightnessVal = Math.round(value);
                            root.activePreset = "";
                            if (!root.syncingSliders) {
                                brightnessDebounce.restart();
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        QQC2.Label {
                            text: "Contraste"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        QQC2.Label {
                            text: root.contrastVal + "%"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                        }
                    }

                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        stepSize: 1
                        value: root.contrastVal
                        onMoved: {
                            root.contrastVal = Math.round(value);
                            root.activePreset = "";
                            if (!root.syncingSliders) {
                                contrastDebounce.restart();
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        QQC2.Label {
                            text: "Nitidez"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        QQC2.Label {
                            text: root.sharpnessVal + "%"
                            color: root.colText
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                        }
                    }

                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        stepSize: 4
                        value: root.sharpnessVal
                        onMoved: {
                            root.sharpnessVal = Math.round(value / 4) * 4;
                            root.activePreset = "";
                            if (!root.syncingSliders) {
                                sharpnessDebounce.restart();
                            }
                        }
                    }
                }
            }

            // Color Tone (RGB Gains)
            SectionCard {
                heading: "TOM DE COR (RGB)"

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    PillButton {
                        label: "Quente"
                        active: root.activeTone === "quente"
                        onClicked: {
                            root.activeTone = "quente";
                            root.activePreset = "";
                            root.runCtl("tone quente");
                        }
                    }
                    PillButton {
                        label: "Neutro"
                        active: root.activeTone === "neutro"
                        onClicked: {
                            root.activeTone = "neutro";
                            root.activePreset = "";
                            root.runCtl("tone neutro");
                        }
                    }
                    PillButton {
                        label: "Frio"
                        active: root.activeTone === "frio"
                        onClicked: {
                            root.activeTone = "frio";
                            root.activePreset = "";
                            root.runCtl("tone frio");
                        }
                    }
                }
            }

            // Quick Presets (2x2 Grid)
            SectionCard {
                heading: "PERFIS RÁPIDOS"

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 6
                    rowSpacing: 6

                    PillButton {
                        label: "Dia"
                        sublabel: "75% • Neutro"
                        active: root.activePreset === "dia"
                        onClicked: {
                            root.activePreset = "dia";
                            root.runCtl("preset dia");
                        }
                    }
                    PillButton {
                        label: "Noite"
                        sublabel: "20% • Quente"
                        active: root.activePreset === "noite"
                        onClicked: {
                            root.activePreset = "noite";
                            root.runCtl("preset noite");
                        }
                    }
                    PillButton {
                        label: "Jogo"
                        sublabel: "85% • Nitidez 68%"
                        active: root.activePreset === "jogo"
                        onClicked: {
                            root.activePreset = "jogo";
                            root.runCtl("preset jogo");
                        }
                    }
                    PillButton {
                        label: "Filme"
                        sublabel: "60% • Contraste 75%"
                        active: root.activePreset === "filme"
                        onClicked: {
                            root.activePreset = "filme";
                            root.runCtl("preset filme");
                        }
                    }
                }
            }

            // Footer Actions
            PillButton {
                label: "Desligar Painel"
                onClicked: {
                    root.expanded = false;
                    root.runCtl("off");
                }
            }

            QQC2.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Atalho rápido: Super + Alt + D troca para o Mac (HDMI)"
                color: root.colMuted
                font.family: root.uiFont
                font.pixelSize: 10
            }
        }
    }
}
