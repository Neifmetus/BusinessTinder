//
//  RootView.swift
//  Erudy
//
//  Created by ilya ilyansky on 09.12.2025.
//

import SwiftUI

struct RootView: View {
    @State private var showLoginScreen = true // Показывать логин при запуске

    var body: some View {
        if showLoginScreen {
            LoginScreen()
        } else {
            MainTabView()
        }
    }
}
