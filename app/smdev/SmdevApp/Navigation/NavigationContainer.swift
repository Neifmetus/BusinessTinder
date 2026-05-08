//
//  NavigationContainer.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI

struct NavigationContainer<Root: View>: View {

    let rootView: Root
    @ObservedObject var coordinator: NavigationCoordinator

    var body: some View {
        NavigationView {
            ZStack {
                rootView
                    .environment(\.navigationCoordinator, coordinator)

                NavigationLink(
                    destination: coordinator.topView,
                    isActive: coordinator.isPushing
                ) {
                    EmptyView()
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }
}
