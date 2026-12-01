import Testing
@testable import CoinCurrently

@Suite("WinnersLosersRepository Tests")
struct WinnersLosersRepositoryTests {

    @Test("getWinnersLosersList returns nil when network fails")
    func getWinnersLosersListReturnsNil() async {
        let mock = MockRepoNetworkManager(getResult: nil)

        let repo = WinnersLosersRepositoryImp(
            networkManager: mock
        )

        let result = await repo.getWinnersLosersList(priceChange: .oneDay)
        #expect(result == nil)
    }

    @Test("concurrent ensureCacheLoaded waits for the slow cache read")
    func concurrentEnsureCacheLoadedPublishesCachedList() async {
        let winnersLosers = WinnersLosers(
            top_gainers: [WinnerLoser(id: "bitcoin")],
            top_losers: [WinnerLoser(id: "ethereum")]
        )
        let mock = MockRepoNetworkManager(
            getCachedResult: winnersLosers,
            getCachedDelayNanoseconds: 80_000_000
        )
        let repo = WinnersLosersRepositoryImp(networkManager: mock)

        await withTaskGroup(of: Void.self) { group in
            group.addTask { await repo.ensureCacheLoaded() }
            group.addTask { await repo.ensureCacheLoaded() }
            group.addTask { await repo.ensureCacheLoaded() }
        }

        #expect(!repo.cachedWinnersLosers.isEmpty)
        // One winners/losers lookup per timeframe, then failed multipleCoins casts do not add extra hits
        // beyond the per-timeframe winner/loser coin lookups attempted after each list hit.
        #expect(await mock.getCachedCallCount >= PriceChange.allCases.count)
        #expect(repo.cachedWinnersLosers[PriceChange.sevenDays.rawValue] != nil)
    }
}
