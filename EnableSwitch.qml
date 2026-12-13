import QtQuick 2.0
import Sailfish.Silica 1.0
import com.jolla.settings 1.0
import Nemo.Configuration 1.0

SettingsToggle {
    name: "Notch ausblenden"
    icon.source: "image://theme/icon-m-device-portrait"
    checked: setting.value
    onToggled: setting.value = !setting.value

    ConfigurationValue {
        id: setting
        key: "/desktop/lipstick-jolla-home/notchband/enabled"
        defaultValue: false
    }
}
