//
//  NotificationsView.swift
//  smdev
//
//  Created by AI on 16.12.2025.
//

import SwiftUI
import UserNotifications

struct NotificationsView: View {
    @Environment(\.navigationCoordinator) private var coordinator
    @State private var notificationPermissionGranted = false
    @State private var showPermissionRequest = false

    private let notifications = NotificationItem.mock

    var body: some View {
        Group {
            if notificationPermissionGranted {
                notificationsContentView
            } else {
                noPermissionView
            }
        }
        .onAppear {
            checkNotificationPermission()
        }
        .alert("Разрешить уведомления?", isPresented: $showPermissionRequest) {
            Button("Разрешить") {
                requestNotificationPermission()
            }
            Button("Не сейчас", role: .cancel) {
                notificationPermissionGranted = false
            }
        } message: {
            Text("Мы будем отправлять уведомления о новых событиях и сообщениях")
        }
    }

    private var notificationsContentView: some View {
        ZStack(alignment: .topLeading) {
            Colors.appBackground.ignoresSafeArea()

            VStack(spacing: 20) {
                header

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(notifications) { item in
                            NotificationRow(item: item,
                                            cardBackground: Colors.cardBackground,
                                            accentYellow: Colors.accentYellow)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 40)
                }
            }
            .padding(.top, 16)
        }
        .navigationBarHidden(true)
    }

    private var noPermissionView: some View {
        ZStack {
            Colors.appBackground.ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "bell.slash.fill")
                    .font(.system(size: 70))
                    .foregroundColor(Colors.accentYellow)
                    .padding(.top, 80)

                Text("Уведомления отключены")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text("Разрешите уведомления, чтобы не пропустить важные события")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Button(action: requestNotificationPermission) {
                    Text("Включить уведомления")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Colors.accentYellow)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.top, 30)

                Button(action: { coordinator?.pop() }) {
                    Text("Назад")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top, 12)
                }

                Spacer()
            }
            .padding()
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack {
            Button(action: { coordinator?.pop() }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .foregroundColor(Colors.accentYellow)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Colors.cardBackground.opacity(0.9))
                .clipShape(Capsule())
            }

            Spacer()

            Text("Notifications")
                .font(.title2.bold())
                .foregroundColor(.white)

            Spacer()

            Spacer()
                .frame(width: 60)
        }
        .padding(.horizontal, 18)
    }

    private func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized, .provisional, .ephemeral:
                    notificationPermissionGranted = true
                case .denied:
                    notificationPermissionGranted = false
                case .notDetermined:
                    showPermissionRequest = true
                @unknown default:
                    notificationPermissionGranted = false
                }
            }
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                notificationPermissionGranted = granted
            }
        }
    }
}

private struct NotificationRow: View {
    let item: NotificationItem
    let cardBackground: Color
    let accentYellow: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Circle()
                .fill(accentYellow)
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: item.icon)
                        .foregroundColor(.black)
                        .font(.system(size: 16, weight: .bold))
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.white)

                Text(item.message)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))

                Text(item.time)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()
        }
        .padding(14)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 6)
    }
}

private struct NotificationItem: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let time: String
    let icon: String
}

private extension NotificationItem {
    static let mock: [NotificationItem] = [
        .init(title: "Friend wants to join",
              message: "Alex wants to attend “Global Tech Summit 2024” with you",
              time: "5 min ago",
              icon: "person.fill.badge.plus"),
        .init(title: "Your liked event is trending",
              message: "“AI in Healthcare Forum” is now liked by 48 people",
              time: "30 min ago",
              icon: "flame.fill"),
        .init(title: "Friend joined an event",
              message: "Anna joined “Design Systems Workshop” you might like",
              time: "1 h ago",
              icon: "person.2.fill"),
        .init(title: "Price drop on saved event",
              message: "“Mobile Dev Conference” you saved is now 20% cheaper",
              time: "Yesterday",
              icon: "tag.fill"),
        .init(title: "Time changed for liked event",
              message: "“Cloud Native Meetup” you liked starts 1 hour later",
              time: "2 days ago",
              icon: "clock.fill"),
        .init(title: "Group forming for liked event",
              message: "3 people created a group for “Women in Tech Brunch” you liked",
              time: "2 days ago",
              icon: "person.3.fill"),
        .init(title: "Similar to your interests",
              message: "New event “AI Ethics Panel” is similar to your liked ones",
              time: "3 days ago",
              icon: "lightbulb.fill"),
        .init(title: "Event reminder",
              message: "“Product Strategy Panel” you saved starts in 2 days",
              time: "4 days ago",
              icon: "bell.fill"),
        .init(title: "Friend’s recommendation",
              message: "Mike recommends you “Security & Privacy Roundtable”",
              time: "5 days ago",
              icon: "star.fill"),
        .init(title: "Almost full",
              message: "“Growth Marketing Bootcamp” you liked has only 5 seats left",
              time: "1 week ago",
              icon: "exclamationmark.triangle.fill")
    ]
}

