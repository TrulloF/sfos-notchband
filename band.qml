                    // notchband begin (added by ~/notchband/install.sh, remove with uninstall.sh)
                    Rectangle {
                        id: notchBand
                        x: 0
                        y: 0
                        z: 100
                        width: parent.width
                        height: SS.Screen.hasCutouts ? (SS.Screen.topCutout.y + SS.Screen.topCutout.height) : 0
                        color: "black"
                        opacity: appLayerItem.contentOpacity
                        visible: notchBandSetting.value && appLayerItem.exposed && height > 0

                        ConfigurationValue {
                            id: notchBandSetting
                            key: "/desktop/lipstick-jolla-home/notchband/enabled"
                            defaultValue: false
                        }
                    }
                    // notchband end
