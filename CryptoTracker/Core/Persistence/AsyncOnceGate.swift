//
//  AsyncOnceGate.swift
//  CoinCurrently
//

import Foundation

/// Runs an async load once. Concurrent callers wait for the same in-flight work
/// instead of returning before the first load finishes.
///
/// Repository actors used to set `hasLoadedFromStorage = true` before awaiting
/// cache I/O. Parallel `ensureCacheLoaded()` calls from Home startup then saw the
/// flag and published empty UI while the first load was still in flight.
final class AsyncOnceGate: @unchecked Sendable {
    private let lock = NSLock()
    private var didComplete = false
    private var isRunning = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func runIfNeeded(_ work: () async -> Void) async {
        enum Action {
            case done
            case wait
            case perform
        }

        lock.lock()
        let action: Action
        if didComplete {
            action = .done
        } else if isRunning {
            action = .wait
        } else {
            isRunning = true
            action = .perform
        }
        lock.unlock()

        switch action {
        case .done:
            return
        case .wait:
            await withCheckedContinuation { continuation in
                lock.lock()
                if didComplete {
                    lock.unlock()
                    continuation.resume()
                } else {
                    waiters.append(continuation)
                    lock.unlock()
                }
            }
        case .perform:
            await work()
            lock.lock()
            didComplete = true
            isRunning = false
            let pending = waiters
            waiters.removeAll()
            lock.unlock()
            pending.forEach { $0.resume() }
        }
    }

    func reset() {
        lock.lock()
        didComplete = false
        isRunning = false
        let pending = waiters
        waiters.removeAll()
        lock.unlock()
        pending.forEach { $0.resume() }
    }
}
