//
//  StorageService.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Storage Service (UserDefaults)

class StorageService {
    
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Keys
    
    private enum Keys {
        static let userProfile = "userProfile"
        static let products = "products"
        static let socialProfiles = "socialProfiles"
        static let prospects = "prospects"
        static let messages = "messages"
        static let searchSettings = "searchSettings"
        static let productPerformance = "productPerformance"
    }
    
    // MARK: - User Profile
    
    func saveUserProfile(_ profile: UserProfile) {
        if let encoded = try? JSONEncoder().encode(profile) {
            userDefaults.set(encoded, forKey: Keys.userProfile)
        }
    }
    
    func loadUserProfile() -> UserProfile? {
        guard let data = userDefaults.data(forKey: Keys.userProfile),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return nil
        }
        return profile
    }
    
    // MARK: - Products
    
    func saveProducts(_ products: [Product]) {
        if let encoded = try? JSONEncoder().encode(products) {
            userDefaults.set(encoded, forKey: Keys.products)
        }
    }
    
    func loadProducts() -> [Product] {
        guard let data = userDefaults.data(forKey: Keys.products),
              let products = try? JSONDecoder().decode([Product].self, from: data) else {
            return []
        }
        return products
    }
    
    // MARK: - Social Profiles
    
    func saveSocialProfiles(_ profiles: [SocialProfile]) {
        if let encoded = try? JSONEncoder().encode(profiles) {
            userDefaults.set(encoded, forKey: Keys.socialProfiles)
        }
    }
    
    func loadSocialProfiles() -> [SocialProfile] {
        guard let data = userDefaults.data(forKey: Keys.socialProfiles),
              let profiles = try? JSONDecoder().decode([SocialProfile].self, from: data) else {
            return []
        }
        return profiles
    }
    
    // MARK: - Prospects
    
    func saveProspects(_ prospects: [Prospect]) {
        if let encoded = try? JSONEncoder().encode(prospects) {
            userDefaults.set(encoded, forKey: Keys.prospects)
        }
    }
    
    func loadProspects() -> [Prospect] {
        guard let data = userDefaults.data(forKey: Keys.prospects),
              let prospects = try? JSONDecoder().decode([Prospect].self, from: data) else {
            return []
        }
        return prospects
    }
    
    // MARK: - Messages
    
    func saveMessages(_ messages: [GeneratedMessage]) {
        if let encoded = try? JSONEncoder().encode(messages) {
            userDefaults.set(encoded, forKey: Keys.messages)
        }
    }
    
    func loadMessages() -> [GeneratedMessage] {
        guard let data = userDefaults.data(forKey: Keys.messages),
              let messages = try? JSONDecoder().decode([GeneratedMessage].self, from: data) else {
            return []
        }
        return messages
    }
    
    // MARK: - Search Settings
    
    func saveSearchSettings(_ settings: SearchSettings) {
        if let encoded = try? JSONEncoder().encode(settings) {
            userDefaults.set(encoded, forKey: Keys.searchSettings)
        }
    }
    
    func loadSearchSettings() -> SearchSettings? {
        guard let data = userDefaults.data(forKey: Keys.searchSettings),
              let settings = try? JSONDecoder().decode(SearchSettings.self, from: data) else {
            return nil
        }
        return settings
    }
    
    // MARK: - Product Performance
    
    func saveProductPerformance(_ performance: [UUID: ProductPerformance]) {
        if let encoded = try? JSONEncoder().encode(performance) {
            userDefaults.set(encoded, forKey: Keys.productPerformance)
        }
    }
    
    func loadProductPerformance() -> [UUID: ProductPerformance] {
        guard let data = userDefaults.data(forKey: Keys.productPerformance),
              let performance = try? JSONDecoder().decode([UUID: ProductPerformance].self, from: data) else {
            return [:]
        }
        return performance
    }
    
    // MARK: - Clear All Data
    
    func clearAllData() {
        userDefaults.removeObject(forKey: Keys.userProfile)
        userDefaults.removeObject(forKey: Keys.products)
        userDefaults.removeObject(forKey: Keys.socialProfiles)
        userDefaults.removeObject(forKey: Keys.prospects)
        userDefaults.removeObject(forKey: Keys.messages)
        userDefaults.removeObject(forKey: Keys.searchSettings)
        userDefaults.removeObject(forKey: Keys.productPerformance)
    }
}
