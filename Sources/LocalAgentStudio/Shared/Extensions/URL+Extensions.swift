import Foundation

extension URL {
    var isDirectory: Bool {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: self.path, isDirectory: &isDir)
        return isDir.boolValue
    }

    var fileName: String {
        self.lastPathComponent
    }

    var fileExtension: String {
        self.pathExtension
    }

    func appendingPath(_ component: String) -> URL {
        self.appendingPathComponent(component)
    }

    func deletingPathExtension() -> URL {
        self.deletingPathExtension()
    }
}
