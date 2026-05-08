//
//  ImageService.swift
//  smdev
//
//  Created by AI on 16.12.2025.
//

import UIKit

/// Сервис, который вытаскивает картинки из конкретных папок ассет-каталога
/// и конвертирует их в массивы.
///
/// Ожидается структура ассетов:
/// - Папка `eventImages`  с наборами `1`, `2`, `3`, ...
/// - Папка `avatarImages` с наборами `1`, `2`, `3`, ...
///
/// Тогда в рантайме картинки доступны по именам:
/// - `"eventImages/1"`, `"eventImages/2"`, ...
/// - `"avatarImages/1"`, `"avatarImages/2"`, ...
///
/// Как только встречаем «дыру» (нет следующего номера) — прекращаем загрузку.
final class ImageService {

    static let shared = ImageService()

    /// Все картинки ивентов из папки `eventImages`.
    let eventImages: [UIImage]

    /// Все аватарки из папки `avatarImages`.
//    let avatarImages: [UIImage]

    private init() {
        self.eventImages = ImageService.loadImages()
    }

    /// Загружает изображения из конкретной папки ассетов, перебирая имена
    /// `<folder>/1`, `<folder>/2`, ... пока `UIImage(named:)` не вернёт `nil`.
    private static func loadImages() -> [UIImage] {
        var result: [UIImage] = []
        let mas = [1, 2, 3, 4, 5, 6, 7]

        for now in mas {
            guard let image = UIImage(named: "\(now)") else { continue }
            result.append(image)
        }

        return result
    }
}


