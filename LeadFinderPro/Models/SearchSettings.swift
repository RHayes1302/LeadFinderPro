//
//  SearchSettings.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Search Settings Model

struct SearchSettings: Codable, Identifiable {
    let id: UUID
    var hashtags: [String]
    var keywords: [String]
    var topics: [String]
    var targetPlatforms: [SocialPlatform]
    var locationFilter: LocationFilter?
    var industries: [String]
    var minMatchScore: Int
    var maxProspectsPerDay: Int
    var isActive: Bool
    var lastSearchDate: Date?
    
    init(
        id: UUID = UUID(),
        hashtags: [String] = [],
        keywords: [String] = [],
        topics: [String] = [],
        targetPlatforms: [SocialPlatform] = SocialPlatform.allCases,
        locationFilter: LocationFilter? = nil,
        industries: [String] = [],
        minMatchScore: Int = 70,
        maxProspectsPerDay: Int = 50,
        isActive: Bool = true,
        lastSearchDate: Date? = nil
    ) {
        self.id = id
        self.hashtags = hashtags
        self.keywords = keywords
        self.topics = topics
        self.targetPlatforms = targetPlatforms
        self.locationFilter = locationFilter
        self.industries = industries
        self.minMatchScore = minMatchScore
        self.maxProspectsPerDay = maxProspectsPerDay
        self.isActive = isActive
        self.lastSearchDate = lastSearchDate
    }
    
    var totalSearchTerms: Int {
        hashtags.count + keywords.count + topics.count
    }
}

// MARK: - Location Filter

struct LocationFilter: Codable {
    var city: String
    var state: String
    var country: String
    var radius: Int // in miles
    
    var displayName: String {
        "\(city), \(state)"
    }
    
    init(
        city: String,
        state: String,
        country: String = "USA",
        radius: Int = 50
    ) {
        self.city = city
        self.state = state
        self.country = country
        self.radius = radius
    }
}
