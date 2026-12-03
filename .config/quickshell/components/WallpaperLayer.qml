import QtQuick
import QtQuick.Effects
import qs.config
import qs.services

// Una capa de imagen con blur, brillo, contraste y tinte.
// WallpaperView usa dos: una visible y otra para el desvanecido.
Image {
    id: img

    property bool shown: false

    asynchronous: true
    cache: true
    smooth: true
    fillMode: Image.PreserveAspectCrop
    opacity: shown ? 1 : 0
    // Un poco más grande con blur para que los bordes no se vean transparentes
    scale: Wallpaper.blurEnabled ? 1.04 : 1

    Behavior on opacity {
        NumberAnimation {
            duration: Config.wallpaperFadeMs
        }
    }

    layer.enabled: true
    layer.smooth: true
    layer.effect: MultiEffect {
        blurEnabled: Wallpaper.blurEnabled
        blur: Config.wallpaperBlurAmount
        blurMax: 64
        autoPaddingEnabled: false

        brightness: Config.wallpaperBrightness
        contrast: Config.wallpaperContrast
        saturation: Config.wallpaperSaturation
        colorizationColor: Config.wallpaperTint
        colorization: Config.wallpaperTintAmount
    }
}
