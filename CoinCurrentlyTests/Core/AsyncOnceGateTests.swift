import Testing
@testable import CoinCurrently

@Suite("AsyncOnceGate")
struct AsyncOnceGateTests {

    @Test("concurrent callers wait for the same in-flight load")
    func concurrentCallersWaitForOneLoad() async {
        let gate = AsyncOnceGate()
        let counter = Counter()

        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<20 {
                group.addTask {
                    await gate.runIfNeeded {
                        try? await Task.sleep(nanoseconds: 50_000_000)
                        await counter.increment()
                    }
                }
            }
        }

        #expect(await counter.value == 1)
    }

    @Test("reset allows the load to run again")
    func resetAllowsAnotherLoad() async {
        let gate = AsyncOnceGate()
        let counter = Counter()

        await gate.runIfNeeded {
            await counter.increment()
        }
        gate.reset()
        await gate.runIfNeeded {
            await counter.increment()
        }

        #expect(await counter.value == 2)
    }
}

private actor Counter {
    private(set) var value = 0

    func increment() {
        value += 1
    }
}
