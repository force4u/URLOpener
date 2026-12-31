import Foundation
import UniformTypeIdentifiers

struct WeblocDocument {
    static let fileExtension = "webloc"

    static func readURL(from fileURL: URL) throws -> String {
        let data = try Data(contentsOf: fileURL)

        var format = PropertyListSerialization.PropertyListFormat.xml
        let plist = try PropertyListSerialization.propertyList(
            from: data,
            options: [],
            format: &format
        )

        guard
            let dict = plist as? [String: Any],
            let urlString = dict["URL"] as? String
        else {
            throw NSError(domain: "WeblocDocument", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "WEBLOCファイルの読み込みに失敗しました。"
            ])
        }

        return urlString
    }

    static func writeURL(_ urlString: String, to fileURL: URL) throws {
        let plist: [String: Any] = [
            "URL": urlString
        ]

        let data = try PropertyListSerialization.data(
            fromPropertyList: plist,
            format: .xml,
            options: 0
        )

        try data.write(to: fileURL, options: .atomic)
    }

    static func suggestedFilename(for urlString: String, date: Date = Date()) -> String {
        let host = URL(string: normalizedURLString(urlString))?.host ?? "Untitled"

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateString = formatter.string(from: date)

        return "\(host)_\(dateString).webloc"
    }

    static func normalizedURLString(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }

        if trimmed.lowercased().hasPrefix("http://") || trimmed.lowercased().hasPrefix("https://") {
            return trimmed
        } else if trimmed.contains("://") {
            return trimmed
        } else {
            return "https://\(trimmed)"
        }
    }
}
