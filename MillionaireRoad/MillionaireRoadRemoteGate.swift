import Foundation
import Network
import UIKit
import WebKit

enum MillionaireRoadRemoteGate {
    static let MillionaireRoadCheckURL = URL(string: "https://milliamaireroad.biz/settings/")!
    private static let MillionaireRoadTimeoutSeconds: TimeInterval = 6

    static func MillionaireRoadResolveDestination() async -> MillionaireRoadLaunchDestination {
        guard await MillionaireRoadHasNetworkConnection() else {
            return .native
        }

        do {
            let response = try await MillionaireRoadFetchResponse()
            await MillionaireRoadSyncCookies(from: response)

            if (400...599).contains(response.statusCode) {
                return .native
            }

            return .web(MillionaireRoadCheckURL)
        } catch {
            return .native
        }
    }

    private static func MillionaireRoadFetchResponse() async throws -> HTTPURLResponse {
        try await withThrowingTaskGroup(of: HTTPURLResponse.self) { group in
            group.addTask {
                var MillionaireRoadRequest = URLRequest(
                    url: MillionaireRoadCheckURL,
                    cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
                    timeoutInterval: MillionaireRoadTimeoutSeconds
                )
                MillionaireRoadRequest.httpMethod = "GET"
                MillionaireRoadRequest.httpShouldHandleCookies = true
                MillionaireRoadRequest.setValue(MillionaireRoadNativeUserAgent, forHTTPHeaderField: "User-Agent")

                let MillionaireRoadSession = URLSession(configuration: MillionaireRoadGateSessionConfiguration, delegate: MillionaireRoadRedirectSessionDelegate(), delegateQueue: nil)
                let (_, response) = try await MillionaireRoadSession.data(for: MillionaireRoadRequest)
                guard let MillionaireRoadHTTPResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                return MillionaireRoadHTTPResponse
            }

            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(MillionaireRoadTimeoutSeconds * 1_000_000_000))
                throw URLError(.timedOut)
            }

            guard let response = try await group.next() else {
                throw URLError(.unknown)
            }
            group.cancelAll()
            return response
        }
    }

    private static var MillionaireRoadGateSessionConfiguration: URLSessionConfiguration {
        let MillionaireRoadConfiguration = URLSessionConfiguration.default
        MillionaireRoadConfiguration.timeoutIntervalForRequest = MillionaireRoadTimeoutSeconds
        MillionaireRoadConfiguration.timeoutIntervalForResource = MillionaireRoadTimeoutSeconds
        MillionaireRoadConfiguration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        MillionaireRoadConfiguration.httpCookieStorage = .shared
        MillionaireRoadConfiguration.httpCookieAcceptPolicy = .always
        MillionaireRoadConfiguration.httpShouldSetCookies = true
        MillionaireRoadConfiguration.waitsForConnectivity = false
        MillionaireRoadConfiguration.httpAdditionalHeaders = [
            "User-Agent": MillionaireRoadNativeUserAgent,
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
            "Accept-Language": Locale.preferredLanguages.prefix(3).joined(separator: ",")
        ]
        return MillionaireRoadConfiguration
    }

    private static func MillionaireRoadIsOfflineError(_ error: Error) -> Bool {
        let MillionaireRoadNSError = error as NSError
        guard MillionaireRoadNSError.domain == NSURLErrorDomain else { return false }

        switch URLError.Code(rawValue: MillionaireRoadNSError.code) {
        case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
            return true
        default:
            return false
        }
    }

    private static func MillionaireRoadIsTimeoutError(_ error: Error) -> Bool {
        let MillionaireRoadNSError = error as NSError
        return MillionaireRoadNSError.domain == NSURLErrorDomain && URLError.Code(rawValue: MillionaireRoadNSError.code) == .timedOut
    }

    private static func MillionaireRoadHasNetworkConnection() async -> Bool {
        await withCheckedContinuation { continuation in
            let MillionaireRoadMonitor = NWPathMonitor()
            let MillionaireRoadQueue = DispatchQueue(label: "MillionaireRoad.MillionaireRoadRemoteGate.NetworkPath")
            let MillionaireRoadState = MillionaireRoadContinuationState()

            MillionaireRoadMonitor.pathUpdateHandler = { path in
                if MillionaireRoadState.resumeOnce() {
                    MillionaireRoadMonitor.cancel()
                    continuation.resume(returning: path.status == .satisfied)
                }
            }

            MillionaireRoadMonitor.start(queue: MillionaireRoadQueue)

            MillionaireRoadQueue.asyncAfter(deadline: .now() + 1.5) {
                if MillionaireRoadState.resumeOnce() {
                    MillionaireRoadMonitor.cancel()
                    continuation.resume(returning: false)
                }
            }
        }
    }

    private final class MillionaireRoadContinuationState: @unchecked Sendable {
        private let MillionaireRoadLock = NSLock()
        private var MillionaireRoadDidResume = false

        func resumeOnce() -> Bool {
            MillionaireRoadLock.lock()
            defer { MillionaireRoadLock.unlock() }
            guard !MillionaireRoadDidResume else { return false }
            MillionaireRoadDidResume = true
            return true
        }
    }

    private static var MillionaireRoadNativeUserAgent: String {
        let MillionaireRoadAppName = Bundle.main.bundleIdentifier ?? "MillionaireRoad"
        let MillionaireRoadAppVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let MillionaireRoadCFNetworkVersion = Bundle(identifier: "com.apple.CFNetwork")?
            .infoDictionary?["CFBundleShortVersionString"] as? String ?? "1490.0.4"
        return "\(MillionaireRoadAppName)/\(MillionaireRoadAppVersion) CFNetwork/\(MillionaireRoadCFNetworkVersion) Darwin/\(MillionaireRoadDarwinVersion)"
    }

    private static var MillionaireRoadDarwinVersion: String {
        var MillionaireRoadSystemInfo = utsname()
        uname(&MillionaireRoadSystemInfo)
        let MillionaireRoadMirror = Mirror(reflecting: MillionaireRoadSystemInfo.release)
        let MillionaireRoadVersion = MillionaireRoadMirror.children.compactMap { child -> String? in
            guard let value = child.value as? Int8, value != 0 else { return nil }
            return String(UnicodeScalar(UInt8(value)))
        }.joined()
        return MillionaireRoadVersion.isEmpty ? "23.0.0" : MillionaireRoadVersion
    }

    private static func MillionaireRoadSyncCookies(from response: HTTPURLResponse) async {
        let MillionaireRoadResponseURL = response.url ?? MillionaireRoadCheckURL
        let MillionaireRoadHeaderCookies = HTTPCookie.cookies(
            withResponseHeaderFields: response.allHeaderFields as? [String: String] ?? [:],
            for: MillionaireRoadResponseURL
        )
        let MillionaireRoadStoredCookies = HTTPCookieStorage.shared.cookies(for: MillionaireRoadResponseURL) ?? []
        let MillionaireRoadCookies = Array(Dictionary(grouping: MillionaireRoadHeaderCookies + MillionaireRoadStoredCookies, by: \.name).compactMap { $0.value.last })
        let MillionaireRoadCookieStore = await WKWebsiteDataStore.default().httpCookieStore

        for cookie in MillionaireRoadCookies {
            await MillionaireRoadCookieStore.MillionaireRoadSetCookieAsync(cookie)
        }
    }

    final class MillionaireRoadRedirectSessionDelegate: NSObject, URLSessionTaskDelegate {
        func urlSession(
            _ MillionaireRoadSession: URLSession,
            task: URLSessionTask,
            willPerformHTTPRedirection response: HTTPURLResponse,
            newRequest MillionaireRoadRequest: URLRequest,
            completionHandler: @escaping (URLRequest?) -> Void
        ) {
            var MillionaireRoadRedirectedRequest = MillionaireRoadRequest
            MillionaireRoadRedirectedRequest.setValue(MillionaireRoadNativeUserAgent, forHTTPHeaderField: "User-Agent")
            MillionaireRoadRedirectedRequest.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
            MillionaireRoadRedirectedRequest.setValue(Locale.preferredLanguages.prefix(3).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
            completionHandler(MillionaireRoadRedirectedRequest)
        }
    }
}

private extension WKHTTPCookieStore {
    func MillionaireRoadSetCookieAsync(_ cookie: HTTPCookie) async {
        await withCheckedContinuation { continuation in
            setCookie(cookie) {
                continuation.resume()
            }
        }
    }
}
