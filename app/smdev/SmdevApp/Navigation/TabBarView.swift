//
//  TabBarView.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI

struct TabBarView: View {

    @EnvironmentObject private var tabCoordinator: TabCoordinator

    var body: some View {
        HStack {
            tabButton(.eventFeed, "calendar")
            tabButton(.second, "smiley")
            tabButton(.profile, "person")
            tabButton(.settings, "gear")
        }
        .padding()
        .padding(.bottom, 10)
        .background(Colors.appBackground)
    }

    private func tabButton(_ tab: TabCoordinator.Tab, _ image: String) -> some View {
        Button {
            tabCoordinator.selectedTab = tab
        } label: {
            Image(systemName: image)
                .font(.system(size: 22))
                .foregroundStyle(Colors.accentYellow)
        }
        .frame(maxWidth: .infinity)
    }
}
