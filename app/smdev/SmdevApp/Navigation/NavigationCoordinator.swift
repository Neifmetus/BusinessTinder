//
//  NavigationCoordinator.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI
import Combine

final class NavigationCoordinator: ObservableObject {

    @Published private var stack: [AnyView] = []

    var isPushing: Binding<Bool> {
        Binding(
            get: { !self.stack.isEmpty },
            set: { if !$0, !self.stack.isEmpty { self.stack.removeLast() } }
        )
    }

    var topView: AnyView {
        stack.last ?? AnyView(EmptyView())
    }

    func push<V: View>(_ view: V) {
        stack.append(
            AnyView(
                view.environment(\.navigationCoordinator, self)
            )
        )
    }

    func pop() {
        guard !stack.isEmpty else { return }
        stack.removeLast()
    }
}

struct NavigationCoordinatorKey: EnvironmentKey {
    static let defaultValue: NavigationCoordinator? = nil
}

extension EnvironmentValues {
    var navigationCoordinator: NavigationCoordinator? {
        get { self[NavigationCoordinatorKey.self] }
        set { self[NavigationCoordinatorKey.self] = newValue }
    }
}
