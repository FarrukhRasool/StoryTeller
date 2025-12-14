//
//  AvaterConfig.swift
//  TodoPharma
//
//  Created by Farrukh on 07/10/2025.
//

final class AvatarConfig {
    static let shared = AvatarConfig()
    
    private init() {}
    
    private(set) var category: String = ""
    private(set) var language: String = ""
    
    func update(category: String, language: String) {
        self.category = category
        self.language = language
    }
}
