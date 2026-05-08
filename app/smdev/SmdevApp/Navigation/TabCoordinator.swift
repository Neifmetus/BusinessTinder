//
//  TabCoordinator.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import Combine
import UIKit
import SwiftUI

final class TabCoordinator: ObservableObject {

    enum Tab {
        case eventFeed
        case second
        case profile
        case settings
    }

    @Published var selectedTab: Tab = .eventFeed

    let eventFeedNavigation = NavigationCoordinator()
    let secondNavigation = NavigationCoordinator()

    @ViewBuilder
    var currentTabView: some View {
        switch selectedTab {
        case .eventFeed:
            NavigationContainer(
                rootView: EventFeedView(),
                coordinator: eventFeedNavigation
            )
        case .second:
            NavigationContainer(
                rootView: SecondView(),
                coordinator: secondNavigation
            )
        case .profile:
            NavigationContainer(
                rootView: ProfileScreenView(),
                coordinator: secondNavigation
            )
        case .settings:
            NavigationContainer(
                rootView: SettingsScreenView(),
                coordinator: secondNavigation
            )
        }
    }
}
