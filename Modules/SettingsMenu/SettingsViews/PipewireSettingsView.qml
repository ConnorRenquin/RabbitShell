pragma ComponentBehavior: Bound

import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import qs.Components
import qs.Components.Styled
import qs.Settings
import qs.Modules.SettingsMenu.SettingsViews.Components
import qs.Services

SettingsPage {
    id: root
    required property string name
    title: name
    description: "Output and input devices, application volume, and shell sounds."

    SettingsSection {
        title: "Devices"
        TextStyled {
            text: "Default output"
            Layout.fillWidth: true
        }
        ComboBoxStyled {
            Layout.fillWidth: true
            model: Audio.sinks.map(node => Audio.getName(node))
            currentIndex: Audio.sinks.findIndex(node => node === Pipewire.defaultAudioSink)
            onActivated: Audio.setAudioSink(Audio.sinks[currentIndex])
        }
        TextStyled {
            text: "Default input"
            Layout.fillWidth: true
        }
        ComboBoxStyled {
            Layout.fillWidth: true
            model: Audio.sources.map(node => Audio.getName(node))
            currentIndex: Audio.sources.findIndex(node => node === Pipewire.defaultAudioSource)
            onActivated: Audio.setAudioSource(Audio.sources[currentIndex])
        }
    }

    GeneratedView {
        Layout.fillWidth: true
        category: "audio"
    }

    SettingsSection {
        title: "Mixer"
        Repeater {
            model: [Audio.sink, ...Audio.links]
            delegate: PipewireControls {
                Layout.fillWidth: true
            }
        }
        Repeater {
            model: Mpris.players
            delegate: MprisControls {
                Layout.fillWidth: true
            }
        }
    }
}
