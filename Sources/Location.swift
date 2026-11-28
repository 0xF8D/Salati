// صلاتي — © 0xF8D · Voidenns
//
// الموقع بالـ GPS (يشتغل بدون نت). اسم المدينة من قائمة مدن داخل التطبيق،
// ولو فيه نت نجيب الاسم الدقيق من Apple.

import CoreLocation
import Foundation

struct City: Identifiable, Hashable {
    let name: String
    let region: String
    let lat: Double
    let lng: Double

    var id: String { name + region }
    var coords: Coordinates { Coordinates(latitude: lat, longitude: lng) }

    static let all: [City] = [
        // السعودية
        City(name: "الرياض", region: "السعودية", lat: 24.7136, lng: 46.6753),
        City(name: "مكة المكرمة", region: "السعودية", lat: 21.4225, lng: 39.8262),
        City(name: "المدينة المنورة", region: "السعودية", lat: 24.4672, lng: 39.6111),
        City(name: "جدة", region: "السعودية", lat: 21.5433, lng: 39.1728),
        City(name: "الدمام", region: "السعودية", lat: 26.4207, lng: 50.0888),
        City(name: "الخبر", region: "السعودية", lat: 26.2172, lng: 50.1971),
        City(name: "الظهران", region: "السعودية", lat: 26.2361, lng: 50.0393),
        City(name: "الأحساء", region: "السعودية", lat: 25.3833, lng: 49.5833),
        City(name: "الجبيل", region: "السعودية", lat: 27.0046, lng: 49.6460),
        City(name: "القطيف", region: "السعودية", lat: 26.5196, lng: 50.0115),
        City(name: "حفر الباطن", region: "السعودية", lat: 28.4328, lng: 45.9708),
        City(name: "الطائف", region: "السعودية", lat: 21.2703, lng: 40.4158),
        City(name: "بريدة", region: "السعودية", lat: 26.3260, lng: 43.9750),
        City(name: "عنيزة", region: "السعودية", lat: 26.0840, lng: 43.9940),
        City(name: "الرس", region: "السعودية", lat: 25.8694, lng: 43.4973),
        City(name: "المجمعة", region: "السعودية", lat: 25.9039, lng: 45.3456),
        City(name: "الزلفي", region: "السعودية", lat: 26.2994, lng: 44.8153),
        City(name: "شقراء", region: "السعودية", lat: 25.2483, lng: 45.2528),
        City(name: "الدوادمي", region: "السعودية", lat: 24.5077, lng: 44.3924),
        City(name: "الخرج", region: "السعودية", lat: 24.1556, lng: 47.3120),
        City(name: "وادي الدواسر", region: "السعودية", lat: 20.4607, lng: 44.7860),
        City(name: "حائل", region: "السعودية", lat: 27.5114, lng: 41.7208),
        City(name: "تبوك", region: "السعودية", lat: 28.3835, lng: 36.5662),
        City(name: "الجوف (سكاكا)", region: "السعودية", lat: 29.9697, lng: 40.2064),
        City(name: "عرعر", region: "السعودية", lat: 30.9753, lng: 41.0381),
        City(name: "القريات", region: "السعودية", lat: 31.3317, lng: 37.3428),
        City(name: "ينبع", region: "السعودية", lat: 24.0895, lng: 38.0618),
        City(name: "العلا", region: "السعودية", lat: 26.6085, lng: 37.9232),
        City(name: "أبها", region: "السعودية", lat: 18.2164, lng: 42.5053),
        City(name: "خميس مشيط", region: "السعودية", lat: 18.3000, lng: 42.7333),
        City(name: "بيشة", region: "السعودية", lat: 19.9842, lng: 42.6053),
        City(name: "الباحة", region: "السعودية", lat: 20.0129, lng: 41.4677),
        City(name: "جازان", region: "السعودية", lat: 16.8892, lng: 42.5511),
        City(name: "نجران", region: "السعودية", lat: 17.4917, lng: 44.1322),
        City(name: "القنفذة", region: "السعودية", lat: 19.1264, lng: 41.0789),
        City(name: "رابغ", region: "السعودية", lat: 22.7986, lng: 39.0349),
        // الخليج
        City(name: "الكويت", region: "الكويت", lat: 29.3759, lng: 47.9774),
        City(name: "المنامة", region: "البحرين", lat: 26.2285, lng: 50.5860),
        City(name: "الدوحة", region: "قطر", lat: 25.2854, lng: 51.5310),
        City(name: "أبوظبي", region: "الإمارات", lat: 24.4539, lng: 54.3773),
        City(name: "دبي", region: "الإمارات", lat: 25.2048, lng: 55.2708),
        City(name: "الشارقة", region: "الإمارات", lat: 25.3463, lng: 55.4209),
        City(name: "العين", region: "الإمارات", lat: 24.2075, lng: 55.7447),
        City(name: "مسقط", region: "عُمان", lat: 23.5880, lng: 58.3829),
        City(name: "صلالة", region: "عُمان", lat: 17.0151, lng: 54.0924),
        // الدول العربية
        City(name: "عمّان", region: "الأردن", lat: 31.9454, lng: 35.9284),
        City(name: "القدس", region: "فلسطين", lat: 31.7683, lng: 35.2137),
        City(name: "بيروت", region: "لبنان", lat: 33.8938, lng: 35.5018),
        City(name: "دمشق", region: "سوريا", lat: 33.5138, lng: 36.2765),
        City(name: "بغداد", region: "العراق", lat: 33.3152, lng: 44.3661),
        City(name: "القاهرة", region: "مصر", lat: 30.0444, lng: 31.2357),
        City(name: "الإسكندرية", region: "مصر", lat: 31.2001, lng: 29.9187),
        City(name: "الخرطوم", region: "السودان", lat: 15.5007, lng: 32.5599),
        City(name: "صنعاء", region: "اليمن", lat: 15.3694, lng: 44.1910),
        City(name: "عدن", region: "اليمن", lat: 12.7855, lng: 45.0187),
        City(name: "طرابلس", region: "ليبيا", lat: 32.8872, lng: 13.1913),
        City(name: "تونس", region: "تونس", lat: 36.8065, lng: 10.1815),
        City(name: "الجزائر", region: "الجزائر", lat: 36.7538, lng: 3.0588),
        City(name: "الرباط", region: "المغرب", lat: 34.0209, lng: -6.8416),
        City(name: "الدار البيضاء", region: "المغرب", lat: 33.5731, lng: -7.5898),
        // العالم
        City(name: "إسطنبول", region: "تركيا", lat: 41.0082, lng: 28.9784),
        City(name: "لندن", region: "بريطانيا", lat: 51.5074, lng: -0.1278),
        City(name: "باريس", region: "فرنسا", lat: 48.8566, lng: 2.3522),
        City(name: "نيويورك", region: "أمريكا", lat: 40.7128, lng: -74.0060),
        City(name: "كوالالمبور", region: "ماليزيا", lat: 3.1390, lng: 101.6869),
        City(name: "جاكرتا", region: "إندونيسيا", lat: -6.2088, lng: 106.8456),
    ]

    /// أقرب مدينة من القائمة (لو قريبة كفاية)
    static func nearest(to c: Coordinates, within km: Double = 40) -> City? {
        let here = CLLocation(latitude: c.latitude, longitude: c.longitude)
        let best = all.min {
            here.distance(from: CLLocation(latitude: $0.lat, longitude: $0.lng))
                < here.distance(from: CLLocation(latitude: $1.lat, longitude: $1.lng))
        }
        guard let best else { return nil }
        let d = here.distance(from: CLLocation(latitude: best.lat, longitude: best.lng)) / 1000
        return d <= km ? best : nil
    }
}

final class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    @Published private(set) var heading: Double?          // من الشمال الحقيقي
    @Published private(set) var headingAccuracy: Double = -1
    @Published private(set) var status: CLAuthorizationStatus

    /// (الإحداثيات، اسم المدينة، الاسم دقيق من Apple؟)
    var onUpdate: ((Coordinates, String, Bool) -> Void)?

    override init() {
        status = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        manager.headingFilter = 1
    }

    var denied: Bool { status == .denied || status == .restricted }

    func request() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break
        }
    }

    func startHeading() {
        guard CLLocationManager.headingAvailable() else { return }
        manager.startUpdatingHeading()
    }

    func stopHeading() {
        manager.stopUpdatingHeading()
    }

    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        status = m.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            m.requestLocation()
        }
    }

    func locationManager(_ m: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        let c = Coordinates(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude)
        let offline = City.nearest(to: c)?.name ?? "موقعي"
        DispatchQueue.main.async { self.onUpdate?(c, offline, false) }

        // اسم أدق لو فيه نت
        geocoder.cancelGeocode()
        geocoder.reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "ar")) { [weak self] marks, _ in
            guard let p = marks?.first, let name = p.locality ?? p.subAdministrativeArea ?? p.administrativeArea else { return }
            DispatchQueue.main.async { self?.onUpdate?(c, name, true) }
        }
    }

    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {}

    func locationManager(_ m: CLLocationManager, didUpdateHeading h: CLHeading) {
        let v = h.trueHeading >= 0 ? h.trueHeading : h.magneticHeading
        heading = v
        headingAccuracy = h.headingAccuracy
    }

    func locationManagerShouldDisplayHeadingCalibration(_ m: CLLocationManager) -> Bool { true }
}
