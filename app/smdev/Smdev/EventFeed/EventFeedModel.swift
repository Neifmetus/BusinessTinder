//
//  EventFeedModel.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import Foundation

struct EventFeedModel: Identifiable {
    let id = UUID().uuidString
    let title: String
    let location: String
    let dateLabel: String
    let timeLabel: String
    let status: String
    let category: String
}

extension EventFeedModel {
    static let mockData: [EventFeedModel] = [
        .init(title: "Global Tech Summit 2024", location: "Moscone Center, San Francisco, CA", dateLabel: "Oct 12", timeLabel: "09:00 AM", status: "Selling Fast", category: "Tech"),
        .init(title: "AI in Healthcare Forum", location: "UCSF Mission Bay, San Francisco, CA", dateLabel: "Oct 18", timeLabel: "01:30 PM", status: "Limited Seats", category: "Tech"),
        .init(title: "Design Systems Workshop", location: "Palace of Fine Arts, San Francisco, CA", dateLabel: "Oct 22", timeLabel: "10:00 AM", status: "Trending", category: "Tech"),
        .init(title: "Cloud Native Meetup", location: "SoMa, San Francisco, CA", dateLabel: "Oct 24", timeLabel: "06:00 PM", status: "New", category: "Tech"),
        .init(title: "Women in Finance Brunch", location: "The Ferry Building, San Francisco, CA", dateLabel: "Oct 27", timeLabel: "11:00 AM", status: "Hot", category: "Finance"),
        .init(title: "Product Strategy Panel", location: "Fort Mason Center, San Francisco, CA", dateLabel: "Nov 02", timeLabel: "03:00 PM", status: "Selling Fast", category: "Marketing")
    ]
}
