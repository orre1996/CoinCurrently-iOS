//
//  MockTestDependencies.swift
//  CoinCurrentlyTests
//
//  Shared mock implementations for repository unit tests.
//

import Testing
import FirebaseRemoteConfig
import FirebaseAuth
@testable import CoinCurrently

// MARK: - Mock Network Manager

actor MockRepoNetworkManager: NetworkManager {
    private var getResult: Any?
    private var getCachedResult: Any?
    private var getRawResult: (Data, HTTPURLResponse)?
    private var postResult: (Any?, Int)
    private var getCachedDelayNanoseconds: UInt64 = 0
    private(set) var getCallCount = 0
    private(set) var getCachedCallCount = 0
    private(set) var getRawCallCount = 0
    private(set) var postCallCount = 0

    init(
        getResult: Any? = nil,
        getCachedResult: Any? = nil,
        getRawResult: (Data, HTTPURLResponse)? = nil,
        postResult: (Any?, Int) = (nil, 404),
        getCachedDelayNanoseconds: UInt64 = 0
    ) {
        self.getResult = getResult
        self.getCachedResult = getCachedResult ?? getResult
        self.getRawResult = getRawResult
        self.postResult = postResult
        self.getCachedDelayNanoseconds = getCachedDelayNanoseconds
    }

    func setGetResult(_ result: Any?) {
        self.getResult = result
    }

    func setGetRawResult(_ result: (Data, HTTPURLResponse)?) {
        self.getRawResult = result
    }

    func setPostResult(_ result: (Any?, Int)) {
        self.postResult = result
    }

    func setCurrentScreen(_ screen: String) {}

    func get<T: Decodable>(endpoint: Endpoint) async -> T? {
        getCallCount += 1
        return getResult as? T
    }

    func getRaw(endpoint: Endpoint) async -> (data: Data, response: HTTPURLResponse)? {
        getRawCallCount += 1
        return getRawResult
    }

    func getCached<T: Decodable>(endpoint: Endpoint) async -> T? {
        getCachedCallCount += 1
        if getCachedDelayNanoseconds > 0 {
            try? await Task.sleep(nanoseconds: getCachedDelayNanoseconds)
        }
        return getCachedResult as? T
    }

    func persistDecodedResponse<T: Encodable>(_ value: T, endpoint: Endpoint) async {}

    func post<G: Codable, T: Codable>(endpoint: Endpoint, bodyStruct: T) async -> (G?, Int) {
        postCallCount += 1
        return (postResult.0 as? G, postResult.1)
    }
}

// MARK: - Mock Firebase Manager

actor MockFirebaseManager: FirebaseManager {
    var alerts = [AlertCoin]()
    var fcmToken: String = ""
    var user: User? = nil

    var configResult: RemoteConfigValue? = nil
    var tokenResult: String? = "mock-token"

    func getConfig(key: RemoteConfigKeys) async -> RemoteConfigValue? { configResult }
    func getConfigBool(key: RemoteConfigKeys) async -> Bool? { configResult?.boolValue }
    func getConfigString(key: RemoteConfigKeys) async -> String? { configResult?.stringValue }
    func getConfigJsonValue<T: Codable>(key: RemoteConfigKeys) async -> T? {
        guard let configValue = configResult?.dataValue else { return nil }
        return try? JSONDecoder().decode(T.self, from: configValue)
    }
    func getUserToken() async -> String? { tokenResult }
    func login() async -> Bool { false }
    func compareVersions(_ v1: String, _ v2: String) -> ComparisonResult { .orderedSame }
    func compareAppVersion(with version: String?) async -> ComparisonResult { .orderedSame }
    func removeUser() async {}
}

// MARK: - Mock Storage Manager

actor MockCachedStorageManager: CachedStorageManager {
    func save<T>(type: Keyable, data: T) where T: Decodable, T: Encodable {}
    func save<T>(type: String, data: T) where T: Decodable, T: Encodable {}
    func load<T>(type: Keyable) -> T? where T: Decodable, T: Encodable { nil }
    func load<T>(type: String) -> T? where T: Decodable, T: Encodable { nil }
    func clear(type: Keyable) -> Bool { true }
    func purge() -> Bool { true }
}

func emptyStorageManager() -> CachedStorageManager {
    MockCachedStorageManager()
}
