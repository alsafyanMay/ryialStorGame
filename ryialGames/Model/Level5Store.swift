import Foundation

/// «الباك إند» المحلي: ملف JSON واحد داخل التطبيق. ما فيه إنترنت ولا حسابات.
nonisolated final class Level5Store {
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("level5.json")
    }

    /// إذا الملف مو موجود أو خربان نبدأ من جديد بدل ما يطيح التطبيق.
    func load() -> Level5Record {
        guard let data = try? Data(contentsOf: fileURL),
              let record = try? JSONDecoder().decode(Level5Record.self, from: data) else {
            return Level5Record()
        }
        return record
    }

    @discardableResult
    func save(_ record: Level5Record) -> Bool {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(record).write(to: fileURL, options: .atomic)
            return true
        } catch {
            return false
        }
    }

    /// لصفحة الأهل: «نبدأ من جديد».
    func reset() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
