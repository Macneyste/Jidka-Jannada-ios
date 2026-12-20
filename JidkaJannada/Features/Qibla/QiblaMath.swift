import Foundation

/// Great-circle bearing to the Kaaba (Android: QiblaMath). Offline; no location is sent anywhere.
enum QiblaMath {
    static let kaabaLatitude = 21.4225
    static let kaabaLongitude = 39.8262

    /// Qibla direction in degrees clockwise from true north (0..<360).
    static func bearing(latitude: Double, longitude: Double) -> Double {
        let p1 = latitude * .pi / 180
        let p2 = kaabaLatitude * .pi / 180
        let dl = (kaabaLongitude - longitude) * .pi / 180
        let y = sin(dl) * cos(p2)
        let x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
        let degrees = atan2(y, x) * 180 / .pi
        return (degrees + 360).truncatingRemainder(dividingBy: 360)
    }

    /// Signed turn from the device heading to the Qibla (-180...180). 0 means facing the Qibla.
    static func relative(qibla: Double, heading: Double) -> Double {
        var delta = (qibla - heading).truncatingRemainder(dividingBy: 360)
        if delta > 180 { delta -= 360 }
        if delta < -180 { delta += 360 }
        return delta
    }

    /// Within this many degrees the user is told they face the Qibla.
    static let alignedTolerance = 5.0
}
