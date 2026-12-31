import Foundation
import SwiftData

@Model
final class Recording {
    var id: UUID
    var title: String
    var contactName: String
    var phoneNumber: String
    var callType: String
    var recordedAt: Date
    var duration: Double
    var audioFilename: String
    var notes: String

    init(
        title: String,
        contactName: String = "",
        phoneNumber: String = "",
        callType: String = "Unknown",
        recordedAt: Date = .now,
        duration: Double = 0,
        audioFilename: String,
        notes: String = ""
    ) {
        self.id = UUID()
        self.title = title
        self.contactName = contactName
        self.phoneNumber = phoneNumber
        self.callType = callType
        self.recordedAt = recordedAt
        self.duration = duration
        self.audioFilename = audioFilename
        self.notes = notes
    }
}
