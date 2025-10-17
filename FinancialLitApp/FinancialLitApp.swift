//
//  FinancialLitAppApp.swift
//  FinancialLitApp
//
//  Created by Admin on 9/22/25.
//

import SwiftUI

@main
struct FinancialLitApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: UnitViewModel())
        }
    }
}
