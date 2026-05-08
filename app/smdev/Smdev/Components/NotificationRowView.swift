//
//  NotificationRowView.swift
//  smdev
//
//  Created by Екатерина Батеева on 16.12.2025.
//

import SwiftUI

struct NotificationRowView: View {
    let avatarSystemName: String
    let avatarColor: Color
    let indicatorColor: Color
    let title: String
    let timeText: String
    let trailingIcon: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                ZStack {
                    Circle()
                        .fill(avatarColor)
                        .frame(width: 52, height: 52)
                    Image(systemName: avatarSystemName)
                        .foregroundColor(.white)
                        .font(.system(size: 26, weight: .medium))
                }

                Circle()
                    .fill(indicatorColor)
                    .frame(width: 10, height: 10)
                    .offset(x: 4, y: 4)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .semibold))
                    .multilineTextAlignment(.leading)

                Text(timeText)
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 14))
            }

            Spacer()

            Image(systemName: trailingIcon)
                .foregroundColor(.yellow)
                .font(.system(size: 18, weight: .semibold))
        }
        .padding(.vertical, 10)
    }
}

extension NotificationRowView {
    init(item: MatchNotificationItem) {
        self.init(
            avatarSystemName: item.avatarSystemName,
            avatarColor: item.avatarColor,
            indicatorColor: item.indicatorColor,
            title: item.title,
            timeText: item.timeText,
            trailingIcon: item.trailingIcon
        )
    }
}
