//
//  MatchesScreenViewModel.swift
//  smdev
//
//  Created by Cursor on 17.12.2025.
//

import Combine
import SwiftUI

struct MatchNotificationItem: Identifiable {
    let id: String
    let avatarSystemName: String
    let avatarColor: Color
    let indicatorColor: Color
    let title: String
    let timeText: String
    let trailingIcon: String
}

final class MatchesScreenViewModel: ObservableObject {
    @Published var todayItems: [MatchNotificationItem]
    @Published var yesterdayItems: [MatchNotificationItem]

    init(
        todayItems: [MatchNotificationItem] = MatchesScreenViewModel.defaultTodayItems,
        yesterdayItems: [MatchNotificationItem] = MatchesScreenViewModel.defaultYesterdayItems
    ) {
        self.todayItems = todayItems
        self.yesterdayItems = yesterdayItems
    }

    private static let defaultTodayItems: [MatchNotificationItem] = [
        MatchNotificationItem(
            id: "today-john",
            avatarSystemName: "person.crop.circle.fill",
            avatarColor: .blue,
            indicatorColor: .yellow,
            title: "John Doe accepted your network invite",
            timeText: "2 mins ago",
            trailingIcon: "person.2.fill"
        ),
        MatchNotificationItem(
            id: "today-sarah",
            avatarSystemName: "person.crop.circle.fill",
            avatarColor: .orange,
            indicatorColor: .yellow,
            title: "Sarah Smith accepted your network invite",
            timeText: "1 hour ago",
            trailingIcon: "person.2.fill"
        ),
        MatchNotificationItem(
            id: "today-summit",
            avatarSystemName: "calendar",
            avatarColor: .yellow,
            indicatorColor: .yellow,
            title: "Tech Summit 2024 is starting in 30 minutes. Don’t miss the keynote!",
            timeText: "30 mins ago",
            trailingIcon: "chevron.right"
        )
    ]

    private static let defaultYesterdayItems: [MatchNotificationItem] = [
        MatchNotificationItem(
            id: "yesterday-michael",
            avatarSystemName: "person.crop.circle.fill",
            avatarColor: .green,
            indicatorColor: .yellow,
            title: "Michael Chen accepted your network invite",
            timeText: "Yesterday",
            trailingIcon: "person.2.fill"
        ),
        MatchNotificationItem(
            id: "yesterday-emily",
            avatarSystemName: "person.crop.circle.fill",
            avatarColor: .pink,
            indicatorColor: .yellow,
            title: "Emily Davis viewed your profile",
            timeText: "Yesterday",
            trailingIcon: "chevron.right"
        )
    ]
}
