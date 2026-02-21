import Foundation
import UserNotifications

struct NotificationService {

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    static func scheduleBillReminder(billId: UUID, providerName: String, amount: Double, dueDate: Date, daysBefore: Int) {
        let content = UNMutableNotificationContent()
        content.title = "💰 Bill Due Soon"
        content.body = "\(providerName) bill of $\(String(format: "%.2f", amount)) due in \(daysBefore) days"
        content.sound = .default

        guard let triggerDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: dueDate) else { return }
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let id = "bill-\(billId.uuidString)-\(daysBefore)"
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func scheduleDisputeFollowUp(letterId: UUID, providerName: String, sentDate: Date) {
        let content = UNMutableNotificationContent()
        content.title = "📋 Dispute Follow-Up"
        content.body = "Time to follow up on your \(providerName) dispute"
        content.sound = .default

        guard let followUpDate = Calendar.current.date(byAdding: .day, value: 14, to: sentDate) else { return }
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour], from: followUpDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let id = "dispute-\(letterId.uuidString)"
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelNotifications(forBill billId: UUID) {
        let prefix = "bill-\(billId.uuidString)"
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let ids = requests.filter { $0.identifier.hasPrefix(prefix) }.map { $0.identifier }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}
