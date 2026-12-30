// صلاتي — © 0xF8D · Voidenns
//
// تنبيهات الأذان بصوت بداية الأذان (٣٠ ثانية، حد iOS للتنبيهات).
// iOS يسمح بـ ٦٤ تنبيه بالكثير، فنجدول ١٢ يوم قدام ونعيد الجدولة كل ما فتحت التطبيق.

import Foundation
import UserNotifications

enum Notifier {
    static let soundName = "adhan.wav"
    static let bellName = "bell.caf"
    private static let prefix = "adhan."
    private static let days = 12

    static func requestPermission(_ done: @escaping () -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            DispatchQueue.main.async(execute: done)
        }
    }

    static func schedule(place: SavedPlace, settings: PrayerSettings) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let old = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
            center.removePendingNotificationRequests(withIdentifiers: old)

            let cal = Calendar.current
            let now = Date()
            var count = 0
            for off in 0..<days {
                guard let d = cal.date(byAdding: .day, value: off, to: now) else { continue }
                let t = PrayerCalculator.times(for: d, at: place.coords)
                for p in Prayer.prayers where settings.adhanOn(p) {
                    let at = settings.adjusted(t.time(p), for: p)

                    // تنبيه قبل الأذان (بصوت جرس)
                    if settings.preReminderOn {
                        let mins = settings.preMinutes
                        let pre = at.addingTimeInterval(-Double(mins) * 60)
                        if pre > now, count < 62 {
                            count += 1
                            let c = UNMutableNotificationContent()
                            c.title = L("اقترب وقت صلاة ","Soon: ") + p.name(on: at)
                            c.body = L("باقي ","") + Fmt.number(mins) + L(" دقائق على الأذان · "," min to adhan · ") + place.name
                            c.sound = UNNotificationSound(named: UNNotificationSoundName(bellName))
                            c.threadIdentifier = "adhan"
                            let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: pre)
                            let trig = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                            let id = prefix + "pre.\(Int(pre.timeIntervalSince1970))"
                            center.add(UNNotificationRequest(identifier: id, content: c, trigger: trig))
                        }
                    }

                    // تنبيه الأذان
                    guard at > now, count < 62 else { continue }
                    count += 1

                    let content = UNMutableNotificationContent()
                    content.title = L("حان وقت صلاة ","Time for ") + p.name(on: at)
                    let iq = settings.iqama(for: p)
                    content.body = L("الله أكبر · ","Allahu Akbar · ") + place.name + L(" · الإقامة بعد "," · Iqama in ") + Fmt.number(iq) + L(" دقيقة"," min")
                    content.sound = UNNotificationSound(named: UNNotificationSoundName(soundName))
                    content.threadIdentifier = "adhan"

                    let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: at)
                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    let id = prefix + "\(Int(at.timeIntervalSince1970))"
                    center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
                }
            }
        }
    }
}

/// يطلع التنبيه بصوته حتى لو التطبيق مفتوح
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        DispatchQueue.main.async { AppModel.shared.tab = .times }
        completionHandler()
    }
}
