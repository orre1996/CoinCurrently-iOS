//
//  Int+Extensions.swift
//  CoinCurrently
//
//  Created by Oscar Berggren on 2022-09-15.
//

import Foundation
import SwiftUI

extension Int {
    var boolValue: Bool {
        self >= 1 ? true : false
    }
    
    var tabName: String {
        switch self {
        case 0:
            return "Home"
        case 1:
            return "Portfolio"
        case 2:
            return "Market"
        case 3:
            return "Settings"
        default:
            return "Error"
        }
    }

#if IS_APP
    var trustColor: Color {
        switch self {
        case 10, 9:
            return .extremeGreed
            
        case 7, 8:
            return .greed
            
        case 5, 6:
            return .neutral
            
        case 3, 4:
            return .fear
            
        case 1,2 :
            return .extremeFear
            
        default:
            return .onSurfaceDim
        }
    }
#endif
}
