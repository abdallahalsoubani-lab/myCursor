import Foundation

extension String {
    var isValidURL: Bool {
        if let url = URL(string: self) {
            return url.scheme != nil && url.host != nil
        }
        return false
    }

    var truncated: String {
        guard self.count > 100 else { return self }
        return String(self.prefix(100)) + "..."
    }

    func lines() -> [String] {
        components(separatedBy: .newlines)
    }

    func indent(by spaces: Int = 2) -> String {
        let indent = String(repeating: " ", count: spaces)
        return lines().map { indent + $0 }.joined(separator: "\n")
    }
}

extension Array where Element == String {
    var joined: String {
        joined(separator: "\n")
    }
}
