import QtQuick

Rectangle {
    // Keep the content upright while the plate leans to the right.
    property real lean: 0.32
    transform: Matrix4x4 {
        matrix: Qt.matrix4x4(1, -lean, 0, height * lean / 2,
                             0, 1, 0, 0,
                             0, 0, 1, 0,
                             0, 0, 0, 1)
    }
    antialiasing: true
}
