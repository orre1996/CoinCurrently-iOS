//
//  NavigationScreens.swift
//  CoinCurrently
//
//  Created by Oscar Berggren on 2024-07-22.
//

import Foundation
import SwiftUI

enum NavigationScreens: Codable, Equatable, Hashable {
    case Home
    case Portfolio
    case Market
    case Settings
    
    // For app use
    case MainFlow
    case CryptoDetail(
        currencyDataModel: CurrencyDataModel
    )
    case CompareCoins(
        cryptoInfo: CurrencyDataModel?,
        priceVolumeModel: PriceVolumeModel?,
        compareId: String
    )
    case AddPortfolioTransaction(
        transactionType: PortfolioTransactionType,
        currencyDataModel: CurrencyDataModel?,
        transaction: PortfolioTransaction?
    )
    case PortfolioSwapTransaction(
        transactionType: PortfolioTransactionType,
        currencyDataModel: CurrencyDataModel?,
        transaction: PortfolioSwapTransaction?
    )
    case ImportWalletTransaction
    case Feedback
    
    // Home
    case FearGreed
    case GlobalMarket
    case GasFees
    
    // Portfolio
    case Search(
        screenCase: SearchScreenCase
    )
    
    case WalletDetails(
        wallet: AddressImport,
        coin: Toplist
    )
    
    // Market
    case NFTDetail(
        nftToplist: NFTToplist
    )
    case CategoryDetail(
        category: CryptoCategory
    )
    case Heatmap(
        category: CryptoCategory?
    )
    case ExchangeDetail(
        exchange: Exchange
    )
    case DerivativeDetail(
        derivative: Derivative,
    )
    case TreasuryDetail(
        treasuryId: String,
        treasuryDetail: TreasuryDetailEntity,
        coinId: String
    )
    
    // More
    case StartTab
    case CurrencySelector
    case Converter
    case PriceAlerts
    
    func rawValue(currentTab: String) -> String {
        switch self {
        case .MainFlow:
            currentTab
        case .CryptoDetail(_):
            "CryptoDetail"
        case .CompareCoins(_, _, _):
            "CompareCoins"
        case .AddPortfolioTransaction(_, _, _):
            "NewPortfolioTransaction"
        case .PortfolioSwapTransaction(_, _, _):
            "PortfolioSwapTransaction"
        case .ImportWalletTransaction:
            "NewImportTransaction"
        case .Feedback:
            "Feedback"
        case .FearGreed:
            "FearGreed"
        case .GlobalMarket:
            "GlobalMarket"
        case .GasFees:
            "GasFees"
        case .Search(_):
            "Search"
        case .WalletDetails(_, _):
            "WalletDetails"
        case .NFTDetail(_):
            "NFTDetail"
        case .CategoryDetail:
            "CategoryDetail"
        case .Heatmap:
            "Heatmap"
        case .ExchangeDetail(_):
            "ExchangeDetail"
        case .DerivativeDetail(_):
            "DerivativeDetail"
        case .TreasuryDetail(_, _, _):
            "TreasuryDetail"
        case .StartTab:
            "StartTab"
        case .CurrencySelector:
            "CurrencySelector"
        case .Converter:
            "Converter"
        case .PriceAlerts:
            "PriceAlerts"
        case .Home:
            "Home"
        case .Portfolio:
            "Portfolio"
        case .Market:
            "Market"
        case .Settings:
            "Settings"
            
        }
    }
}
