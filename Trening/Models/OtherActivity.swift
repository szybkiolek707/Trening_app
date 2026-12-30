import Foundation
import SwiftData

@Model
final class OtherActivity {
    var id: UUID = UUID()
    var sportName: String = ""
    var date: Date = Date.now
    var durationMinutes: Int = 60
    var note: String = ""

    init(
        sportName: String,
        date: Date = .now,
        durationMinutes: Int = 60,
        note: String = ""
    ) {
        self.id = UUID()
        self.sportName = sportName
        self.date = date
        self.durationMinutes = durationMinutes
        self.note = note
    }
}
