//
//  String+format.swift
//  smdev
//
//  Created by Екатерина Батеева on 17.12.2025.
//

import Foundation

extension String {
    
    func dateFromServerDateTime() -> String? {
        formatDateTime(with: "dd.MM.yyyy")
    }
    
    func timeFromServerDateTime() -> String? {
        formatDateTime(with: "HH:mm")
    }
    
    private func formatDateTime(with dateTimeFormat: String) -> String? {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]

        if let date = isoFormatter.date(from: self) {

            // 2. Format to "HH:mm"
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = dateTimeFormat
            timeFormatter.locale = Locale(identifier: "ru_RU")

            let formattedTime = timeFormatter.string(from: date)
            return formattedTime // 18:30
        }
        
        return nil
    }
}
