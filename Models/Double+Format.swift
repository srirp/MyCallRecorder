import Foundation

extension Double {
    var formattedDuration: String {
        let total = max(0, Int(self))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
