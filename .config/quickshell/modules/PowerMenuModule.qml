import QtQuick
import Quickshell
import "../services"
import "../components"

PillContainer {
    id: root

    required property var barWindow
    readonly property bool popupOpen: controlPopup.open
    property bool wifiMenuOpen: false
    property var passwordTarget: null
    property bool showPassword: false
    property string eapMethod: "peap"
    property string eapPhase2: "mschapv2"
    readonly property bool isEnterprisePrompt: BarState.isWifiEnterprise(passwordTarget)
    readonly property bool needsKeyboardFocus: wifiMenuOpen && passwordTarget !== null

    onPopupOpenChanged: {
        if (!popupOpen) {
            wifiMenuOpen = false;
            passwordTarget = null;
            showPassword = false;
            BarState.wifiError = "";
            BarState.setWifiScanning(false);
        }
    }

    function openPasswordPrompt(net) {
        passwordTarget = net;
        showPassword = false;
        eapMethod = "peap";
        eapPhase2 = "mschapv2";
        identityInput.text = "";
        passwordInput.text = "";
        BarState.wifiError = "";
        Qt.callLater(() => {
            if (BarState.isWifiEnterprise(net)) {
                identityInput.forceActiveFocus();
            } else {
                passwordInput.forceActiveFocus();
            }
        });
    }

    function submitPassword() {
        if (!passwordTarget || passwordInput.text.length === 0) return;
        const target = passwordTarget;
        const psk = passwordInput.text;
        const ident = identityInput.text.trim();
        const isEnt = BarState.isWifiEnterprise(target);
        if (isEnt && ident.length === 0) {
            identityInput.forceActiveFocus();
            return;
        }
        const eap = eapMethod;
        const phase2 = eapPhase2;
        passwordTarget = null;
        showPassword = false;
        identityInput.text = "";
        passwordInput.text = "";
        if (isEnt) {
            BarState.connectWifiEnterprise(target, ident, psk, eap, phase2);
        } else {
            BarState.connectWifi(target, psk);
        }
    }

    horizontalPadding: 6

    ModuleItem {
        text: "󱪇"
        fontSize: BarState.iconFontSize
        horizontalPadding: 10
        horizontalMargin: 1
        baseColor: BarState.accent
        hoverColor: BarState.hoverColor
        onClicked: Quickshell.execDetached(["footclient"])
    }

    HoverPopup {
        id: controlPopup
        barWindow: root.barWindow
        anchorItem: root
        triggerHovered: root.hovered
        popupPadding: 12
        forceOpen: sliderMouse.pressed || root.passwordTarget !== null
        closeDelayMs: 60

        Column {
            width: 264
            spacing: 10

            // Row 1: Poweroff & Reboot
            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: (parent.width - parent.spacing) / 2
                    height: 34
                    color: poweroffMouse.containsMouse
                        ? Qt.rgba(243 / 255, 139 / 255, 168 / 255, 0.16)
                        : Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: BarState.pillBorder

                    BarText {
                        anchors.centerIn: parent
                        text: "⏻"
                        font.pixelSize: 18
                        color: poweroffMouse.containsMouse ? BarState.hoverColor : BarState.poweroffColor
                    }

                    MouseArea {
                        id: poweroffMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["systemctl", "poweroff"])
                    }
                }

                Rectangle {
                    width: (parent.width - parent.spacing) / 2
                    height: 34
                    color: rebootMouse.containsMouse
                        ? Qt.rgba(249 / 255, 226 / 255, 175 / 255, 0.16)
                        : Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: BarState.pillBorder

                    BarText {
                        anchors.centerIn: parent
                        text: "🗘"
                        font.pixelSize: 18
                        color: rebootMouse.containsMouse ? BarState.hoverColor : BarState.rebootColor
                    }

                    MouseArea {
                        id: rebootMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["systemctl", "reboot"])
                    }
                }
            }

            // Row 2: Volume slider + percentage
            Rectangle {
                width: parent.width
                height: 36
                color: Qt.rgba(1, 1, 1, 0.04)
                border.width: 1
                border.color: BarState.pillBorder

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    ModuleItem {
                        readonly property var icons: ["", "", ""]
                        readonly property string icon: {
                            const idx = Math.min(2, Math.floor(BarState.audioVolumePct * 3 / 101));
                            return icons[Math.max(0, idx)];
                        }

                        height: parent.height
                        text: BarState.audioMuted ? "󰖁" : icon
                        fontSize: 16
                        horizontalPadding: 2
                        horizontalMargin: 0
                        baseColor: BarState.accent
                        hoverColor: BarState.hoverColor
                        onClicked: BarState.toggleMute()
                        onWheeled: wheel => BarState.stepVolume(wheel.angleDelta.y > 0 ? 0.02 : -0.02)
                    }

                    Item {
                        width: parent.width - 24 - 46 - (parent.spacing * 2)
                        height: parent.height

                        Rectangle {
                            id: trough
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 8
                            color: BarState.sliderTrough

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, Math.min(1.0, BarState.audioVolumePct / 100.0)) * parent.width
                                color: BarState.accent
                            }

                            MouseArea {
                                id: sliderMouse
                                anchors.fill: parent
                                anchors.topMargin: -10
                                anchors.bottomMargin: -10
                                cursorShape: Qt.PointingHandCursor
                                preventStealing: true

                                function applyMouse(mx) {
                                    const ratio = Math.max(0, Math.min(1.0, mx / trough.width));
                                    BarState.setVolume(ratio);
                                }

                                onPressed: mouse => applyMouse(mouse.x)
                                onPositionChanged: mouse => {
                                    if (pressed) applyMouse(mouse.x);
                                }
                                onWheel: wheel => BarState.stepVolume(wheel.angleDelta.y > 0 ? 0.02 : -0.02)
                            }
                        }
                    }

                    BarText {
                        width: 46
                        height: parent.height
                        horizontalAlignment: Text.AlignRight
                        text: BarState.audioVolumePct + "%"
                        font.pixelSize: 14
                        color: BarState.audioMuted ? BarState.inactiveWorkspace : BarState.accent
                    }
                }
            }

            // Row 3: Connected network name (click to toggle Wi-Fi list)
            Rectangle {
                width: parent.width
                height: 34
                color: netMouse.containsMouse || root.wifiMenuOpen
                    ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.14)
                    : Qt.rgba(1, 1, 1, 0.04)
                border.width: 1
                border.color: BarState.pillBorder

                readonly property string netIcon: {
                    if (!BarState.networkConnected) return "";
                    return BarState.networkIsWifi ? "" : "";
                }

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10

                    BarText {
                        id: netIconLabel
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.netIcon
                        font.pixelSize: 15
                        color: BarState.networkConnected ? BarState.accent : BarState.criticalColor
                    }

                    BarText {
                        anchors.left: netIconLabel.right
                        anchors.leftMargin: 8
                        anchors.right: netRightRow.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: BarState.networkDisplayName
                        font.pixelSize: 14
                        color: BarState.networkConnected ? BarState.textDefault : BarState.inactiveWorkspace
                        elide: Text.ElideRight
                    }

                    Row {
                        id: netRightRow
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        BarText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: BarState.networkConnected && BarState.networkIsWifi
                            text: BarState.networkSignalPct + "%"
                            font.pixelSize: 13
                            color: BarState.inactiveWorkspace
                        }

                        BarText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: BarState.wifiAvailable
                            text: root.wifiMenuOpen ? "▴" : "▾"
                            font.pixelSize: 12
                            color: BarState.accent
                        }
                    }
                }

                MouseArea {
                    id: netMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: BarState.wifiAvailable
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.wifiMenuOpen = !root.wifiMenuOpen;
                        BarState.setWifiScanning(root.wifiMenuOpen);
                        if (!root.wifiMenuOpen) {
                            root.passwordTarget = null;
                            root.showPassword = false;
                            BarState.wifiError = "";
                        }
                    }
                }
            }

            // Expandable Wi-Fi menu
            Rectangle {
                visible: root.wifiMenuOpen && BarState.wifiAvailable
                width: parent.width
                implicitHeight: wifiCol.implicitHeight + 16
                color: Qt.rgba(1, 1, 1, 0.03)
                border.width: 1
                border.color: BarState.pillBorder

                Column {
                    id: wifiCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 6

                    // Wi-Fi controls row
                    Row {
                        width: parent.width
                        spacing: 6

                        Rectangle {
                            width: 58
                            height: 26
                            color: wifiToggleMouse.containsMouse
                                ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.2)
                                : Qt.rgba(1, 1, 1, 0.05)
                            border.width: 1
                            border.color: BarState.pillBorder

                            BarText {
                                anchors.centerIn: parent
                                text: BarState.wifiEnabled ? "On" : "Off"
                                font.pixelSize: 12
                                color: BarState.wifiEnabled ? BarState.accent : BarState.inactiveWorkspace
                            }

                            MouseArea {
                                id: wifiToggleMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.passwordTarget = null;
                                    BarState.toggleWifi();
                                }
                            }
                        }

                        Rectangle {
                            width: 64
                            height: 26
                            visible: BarState.wifiEnabled
                            color: wifiScanMouse.containsMouse
                                ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.2)
                                : Qt.rgba(1, 1, 1, 0.05)
                            border.width: 1
                            border.color: BarState.pillBorder

                            BarText {
                                anchors.centerIn: parent
                                text: "󰑐 Scan"
                                font.pixelSize: 12
                                color: wifiScanMouse.containsMouse ? BarState.hoverColor : BarState.textDefault
                            }

                            MouseArea {
                                id: wifiScanMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    BarState.setWifiScanning(false);
                                    BarState.setWifiScanning(true);
                                }
                            }
                        }

                        Item {
                            width: Math.max(0, parent.width - 58 - (BarState.wifiEnabled ? 64 + 6 : 0) - (disconnectBtn.visible ? disconnectBtn.width + 6 : 0) - 6)
                            height: 1
                        }

                        Rectangle {
                            id: disconnectBtn
                            visible: BarState.networkConnected && BarState.networkIsWifi && BarState.activeWifiNetwork !== null
                            width: 82
                            height: 26
                            color: wifiDiscMouse.containsMouse
                                ? Qt.rgba(243 / 255, 139 / 255, 168 / 255, 0.2)
                                : Qt.rgba(1, 1, 1, 0.05)
                            border.width: 1
                            border.color: BarState.pillBorder

                            BarText {
                                anchors.centerIn: parent
                                text: "Disc."
                                font.pixelSize: 12
                                color: BarState.criticalColor
                            }

                            MouseArea {
                                id: wifiDiscMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: BarState.disconnectWifi(BarState.activeWifiNetwork)
                            }
                        }
                    }

                    // Error banner
                    BarText {
                        visible: BarState.wifiError !== ""
                        width: parent.width
                        text: BarState.wifiError
                        font.pixelSize: 12
                        color: BarState.criticalColor
                        wrapMode: Text.WordWrap
                    }

                    // Password prompt for new secured network
                    Rectangle {
                        visible: root.passwordTarget !== null
                        width: parent.width
                        implicitHeight: pwdCol.implicitHeight + 12
                        color: Qt.rgba(0, 0, 0, 0.25)
                        border.width: 1
                        border.color: BarState.accent

                        Column {
                            id: pwdCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 6
                            spacing: 6

                            BarText {
                                width: parent.width
                                text: root.passwordTarget
                                    ? ((root.isEnterprisePrompt ? "Login: " : "Password: ") + root.passwordTarget.name)
                                    : ""
                                font.pixelSize: 12
                                color: BarState.accent
                                elide: Text.ElideRight
                            }

                            // Enterprise login (Identity) field
                            Rectangle {
                                visible: root.isEnterprisePrompt
                                width: parent.width
                                height: 28
                                color: Qt.rgba(1, 1, 1, 0.06)
                                border.width: 1
                                border.color: identityInput.activeFocus ? BarState.accent : BarState.pillBorder

                                TextInput {
                                    id: identityInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    verticalAlignment: TextInput.AlignVCenter
                                    font.family: BarState.fontFamily
                                    font.pixelSize: 13
                                    color: BarState.textDefault
                                    selectionColor: BarState.accent
                                    clip: true

                                    KeyNavigation.tab: passwordInput
                                    Keys.onReturnPressed: passwordInput.forceActiveFocus()
                                    Keys.onEnterPressed: passwordInput.forceActiveFocus()
                                    Keys.onEscapePressed: {
                                        root.passwordTarget = null;
                                        root.showPassword = false;
                                    }
                                }

                                BarText {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: identityInput.text.length === 0
                                    text: "Login / Identity..."
                                    font.pixelSize: 12
                                    color: BarState.inactiveWorkspace
                                }
                            }

                            // EAP mode selector for Enterprise networks
                            Row {
                                visible: root.isEnterprisePrompt
                                width: parent.width
                                spacing: 6

                                readonly property var modes: [
                                    { label: "PEAP", eap: "peap", phase2: "mschapv2" },
                                    { label: "TTLS+PAP", eap: "ttls", phase2: "pap" },
                                    { label: "TTLS+MS2", eap: "ttls", phase2: "mschapv2" }
                                ]

                                Repeater {
                                    model: parent.modes

                                    Rectangle {
                                        required property var modelData
                                        readonly property bool selected: root.eapMethod === modelData.eap && root.eapPhase2 === modelData.phase2

                                        width: (parent.width - parent.spacing * 2) / 3
                                        height: 22
                                        color: selected
                                            ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.22)
                                            : Qt.rgba(1, 1, 1, 0.04)
                                        border.width: 1
                                        border.color: selected ? BarState.accent : BarState.pillBorder

                                        BarText {
                                            anchors.centerIn: parent
                                            text: modelData.label
                                            font.pixelSize: 10
                                            color: selected ? BarState.textDefault : BarState.inactiveWorkspace
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                root.eapMethod = modelData.eap;
                                                root.eapPhase2 = modelData.phase2;
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 28
                                color: Qt.rgba(1, 1, 1, 0.06)
                                border.width: 1
                                border.color: passwordInput.activeFocus ? BarState.accent : BarState.pillBorder

                                TextInput {
                                    id: passwordInput
                                    anchors.left: parent.left
                                    anchors.right: eyeBtn.left
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 4
                                    verticalAlignment: TextInput.AlignVCenter
                                    font.family: BarState.fontFamily
                                    font.pixelSize: 13
                                    color: BarState.textDefault
                                    selectionColor: BarState.accent
                                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                                    clip: true

                                    KeyNavigation.backtab: identityInput
                                    Keys.onReturnPressed: root.submitPassword()
                                    Keys.onEnterPressed: root.submitPassword()
                                    Keys.onEscapePressed: {
                                        root.passwordTarget = null;
                                        root.showPassword = false;
                                    }
                                }

                                BarText {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: passwordInput.text.length === 0
                                    text: "Enter password..."
                                    font.pixelSize: 12
                                    color: BarState.inactiveWorkspace
                                }

                                Item {
                                    id: eyeBtn
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: 26

                                    BarText {
                                        anchors.centerIn: parent
                                        text: root.showPassword ? "󰈉" : "󰈈"
                                        font.pixelSize: 14
                                        color: eyeMouse.containsMouse ? BarState.hoverColor : BarState.inactiveWorkspace
                                    }

                                    MouseArea {
                                        id: eyeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.showPassword = !root.showPassword;
                                            passwordInput.forceActiveFocus();
                                        }
                                    }
                                }
                            }

                            Row {
                                width: parent.width
                                spacing: 6

                                Rectangle {
                                    width: (parent.width - parent.spacing) / 2
                                    height: 26
                                    color: pwdOkMouse.containsMouse
                                        ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.25)
                                        : Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.14)
                                    border.width: 1
                                    border.color: BarState.accent

                                    BarText {
                                        anchors.centerIn: parent
                                        text: "Connect"
                                        font.pixelSize: 12
                                        color: BarState.textDefault
                                    }

                                    MouseArea {
                                        id: pwdOkMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.submitPassword()
                                    }
                                }

                                Rectangle {
                                    width: (parent.width - parent.spacing) / 2
                                    height: 26
                                    color: pwdCancelMouse.containsMouse
                                        ? Qt.rgba(243 / 255, 139 / 255, 168 / 255, 0.2)
                                        : Qt.rgba(1, 1, 1, 0.05)
                                    border.width: 1
                                    border.color: BarState.pillBorder

                                    BarText {
                                        anchors.centerIn: parent
                                        text: "Cancel"
                                        font.pixelSize: 12
                                        color: BarState.inactiveWorkspace
                                    }

                                    MouseArea {
                                        id: pwdCancelMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.passwordTarget = null;
                                            root.showPassword = false;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Empty / off message
                    BarText {
                        visible: !BarState.wifiEnabled || BarState.wifiNetworks.length === 0
                        width: parent.width
                        height: 26
                        horizontalAlignment: Text.AlignHCenter
                        text: !BarState.wifiEnabled ? "Wi-Fi is off" : "Scanning..."
                        font.pixelSize: 12
                        color: BarState.inactiveWorkspace
                    }

                    // Scrollable network list
                    ListView {
                        visible: BarState.wifiEnabled && BarState.wifiNetworks.length > 0
                        width: parent.width
                        height: Math.min(contentHeight, 170)
                        spacing: 4
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: BarState.wifiEnabled ? BarState.wifiNetworks : []

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isConnecting: BarState.isWifiConnecting(modelData)
                            readonly property bool isSecured: BarState.isWifiSecured(modelData)

                            width: ListView.view.width
                            height: 30
                            color: modelData.connected
                                ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.16)
                                : (netItemMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.03))
                            border.width: 1
                            border.color: modelData.connected ? BarState.accent : BarState.pillBorder

                            MouseArea {
                                id: netItemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.connected) {
                                        BarState.disconnectWifi(modelData);
                                    } else if (modelData.known || !parent.isSecured) {
                                        root.passwordTarget = null;
                                        BarState.connectWifi(modelData, "");
                                    } else {
                                        root.openPasswordPrompt(modelData);
                                    }
                                }
                            }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 6
                                spacing: 6

                                BarText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 34
                                    text: BarState.signalToPct(modelData.signalStrength) + "%"
                                    font.pixelSize: 11
                                    color: modelData.connected ? BarState.accent : BarState.inactiveWorkspace
                                }

                                BarText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 34 - rightBadges.width - 12
                                    text: modelData.name
                                    font.pixelSize: 13
                                    color: modelData.connected ? BarState.textDefault : (modelData.known ? BarState.hoverColor : BarState.textDefault)
                                    elide: Text.ElideRight
                                }

                                Row {
                                    id: rightBadges
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 5

                                    BarText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: parent.parent.parent.isConnecting
                                        text: "…"
                                        font.pixelSize: 13
                                        color: BarState.accent
                                    }

                                    BarText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: parent.parent.parent.isSecured && !modelData.connected
                                        text: "󰌾"
                                        font.pixelSize: 12
                                        color: BarState.inactiveWorkspace
                                    }

                                    Item {
                                        visible: modelData.known && !modelData.connected
                                        width: 18
                                        height: 22
                                        anchors.verticalCenter: parent.verticalCenter

                                        BarText {
                                            anchors.centerIn: parent
                                            text: "󰆴"
                                            font.pixelSize: 13
                                            color: forgetMouse.containsMouse ? BarState.criticalColor : BarState.inactiveWorkspace
                                        }

                                        MouseArea {
                                            id: forgetMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: mouse => {
                                                mouse.accepted = true;
                                                BarState.forgetWifi(modelData);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Row 4: Bluetooth status, Battery (laptop only) & Language
            Row {
                width: parent.width
                spacing: 8

                readonly property real availableWidth: width - (BarState.hasBattery ? spacing * 2 : spacing)

                Rectangle {
                    width: parent.availableWidth * (BarState.hasBattery ? 0.46 : 0.62)
                    height: 34
                    color: btMouse.containsMouse
                        ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.14)
                        : Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: BarState.pillBorder

                    readonly property string btIcon: {
                        if (!BarState.btAvailable || !BarState.btEnabled) return "󰂲";
                        return BarState.btConnectedDevice ? "󰂱" : "󰂯";
                    }

                    readonly property string btLabel: {
                        if (!BarState.btAvailable) return "N/A";
                        if (!BarState.btEnabled) return "Off";
                        return BarState.btConnectedDevice || "On";
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 7

                        BarText {
                            height: parent.height
                            text: parent.parent.btIcon
                            font.pixelSize: 16
                            color: BarState.btEnabled ? BarState.accent : BarState.inactiveWorkspace
                        }

                        BarText {
                            width: parent.width - 23
                            height: parent.height
                            text: parent.parent.btLabel
                            font.pixelSize: 14
                            color: BarState.btEnabled ? BarState.textDefault : BarState.inactiveWorkspace
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: btMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: BarState.btAvailable
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: BarState.toggleBluetooth()
                    }
                }

                Rectangle {
                    visible: BarState.hasBattery
                    width: parent.availableWidth * 0.30
                    height: 34
                    color: Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: BarState.pillBorder

                    Row {
                        anchors.centerIn: parent
                        spacing: 5

                        BarText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: BarState.batteryIcon
                            font.pixelSize: 15
                            color: BarState.batteryCritical ? BarState.criticalColor : BarState.accent
                        }

                        BarText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: BarState.batteryPct + "%"
                            font.pixelSize: 14
                            color: BarState.batteryCritical ? BarState.criticalColor : BarState.textDefault
                        }
                    }
                }

                Rectangle {
                    width: parent.availableWidth * (BarState.hasBattery ? 0.24 : 0.38)
                    height: 34
                    color: langMouse.containsMouse
                        ? Qt.rgba(203 / 255, 166 / 255, 247 / 255, 0.14)
                        : Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: BarState.pillBorder

                    BarText {
                        anchors.centerIn: parent
                        text: "󰇧 " + BarState.shortLanguage
                        font.pixelSize: 15
                        color: langMouse.containsMouse ? BarState.hoverColor : BarState.accent
                    }

                    MouseArea {
                        id: langMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: BarState.cycleLanguage()
                    }
                }
            }
        }
    }
}
