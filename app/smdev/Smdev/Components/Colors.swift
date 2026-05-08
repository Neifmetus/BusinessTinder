//
//  Colors.swift
//  smdev
//
//  Created by Cursor on 17.12.2025.
//

import SwiftUI

struct Colors {
    /// Main app screens (feed, tab bar, notifications, matches, login).
    static let appBackground = Color(red: 31 / 255, green: 30 / 255, blue: 16 / 255)
    static let cardBackground = Color(red: 44 / 255, green: 45 / 255, blue: 28 / 255)
    static let accentYellow = Color(red: 232 / 255, green: 204 / 255, blue: 31 / 255)

    /// Section subtitles (e.g. Matches list headers).
    static let sectionTitleMuted = Color.white.opacity(0.55)

    /// Discovery / network matcher screen.
    static let discoveryBackground = Color(red: 23 / 255, green: 21 / 255, blue: 10 / 255)
    static let discoveryAccentYellow = Color(red: 1, green: 0.92, blue: 0.05)
    static let discoveryHeaderAvatarFill = Color(red: 0.9, green: 0.8, blue: 0.6)
}
