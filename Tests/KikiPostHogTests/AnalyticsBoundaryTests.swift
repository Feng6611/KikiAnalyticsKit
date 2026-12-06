import Foundation
import XCTest

final class AnalyticsBoundaryTests: XCTestCase {
    private var packageRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    func testCoreModuleNeverImportsPostHog() throws {
        let coreURL = packageRoot.appendingPathComponent("Sources/KikiAnalytics")
        let files = try FileManager.default.contentsOfDirectory(
            at: coreURL,
            includingPropertiesForKeys: nil
        ).filter { $0.pathExtension == "swift" }
        for file in files {
            let content = try String(contentsOf: file, encoding: .utf8)
            XCTAssertFalse(
                content.contains("import PostHog"),
                "\(file.lastPathComponent) must not import PostHog"
            )
        }
    }

    func testSuiteNeverStartsLivePostHogSDK() throws {
        let testsURL = packageRoot.appendingPathComponent("Tests")
        let enumerator = FileManager.default.enumerator(at: testsURL, includingPropertiesForKeys: nil)
        let forbidden = ["PostHogSDK.shared.setup(", "PostHogSDK.with("]
        while let url = enumerator?.nextObject() as? URL {
            guard url.pathExtension == "swift", url.lastPathComponent != "AnalyticsBoundaryTests.swift" else {
                continue
            }
            let content = try String(contentsOf: url, encoding: .utf8)
            for pattern in forbidden {
                XCTAssertFalse(
                    content.contains(pattern),
                    "\(url.lastPathComponent) must stay offline and never call \(pattern)"
                )
            }
        }
    }

    func testCheckPostHogConfigScriptRejectsMissingOrPlaceholderAndAcceptsValidToken() throws {
        let scriptURL = packageRoot.appendingPathComponent("script/check_posthog_config.sh")
        XCTAssertTrue(FileManager.default.fileExists(atPath: scriptURL.path))

        func run(token: String?) throws -> Int32 {
            let tmp = FileManager.default.temporaryDirectory
                .appendingPathComponent("kiki-posthog-check-\(UUID().uuidString)")
            let contentsDir = tmp.appendingPathComponent("Demo.app/Contents")
            try FileManager.default.createDirectory(at: contentsDir, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: tmp) }

            var plist: [String: Any] = ["CFBundleIdentifier": "com.example.demo"]
            if let token {
                plist["KikiPostHogProjectToken"] = token
            }
            let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
            try data.write(to: contentsDir.appendingPathComponent("Info.plist"))

            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/sh")
            process.arguments = [scriptURL.path, tmp.appendingPathComponent("Demo.app").path]
            process.standardOutput = Pipe()
            process.standardError = Pipe()
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus
        }

        XCTAssertEqual(try run(token: "phc_validExampleToken123"), 0)
        XCTAssertNotEqual(try run(token: nil), 0)
        XCTAssertNotEqual(try run(token: "$(KIKI_POSTHOG_PROJECT_TOKEN)"), 0)
        XCTAssertNotEqual(try run(token: "placeholder"), 0)
    }
}
