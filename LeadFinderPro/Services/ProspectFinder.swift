//
//  ProspectFinder.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Prospect Finder Service

@MainActor
class ProspectFinderService: ObservableObject {
    
    @Published var isSearching = false
    @Published var foundProspects: [Prospect] = []
    @Published var searchProgress: Double = 0.0
    @Published var lastSearchDate: Date?
    
    private var searchSettings: SearchSettings
    
    init(searchSettings: SearchSettings = SearchSettings()) {
        self.searchSettings = searchSettings
    }
    
    // MARK: - Find Prospects
    
    func findProspects(limit: Int = 50) async -> [Prospect] {
        
        isSearching = true
        searchProgress = 0.0
        foundProspects = []
        
        var allProspects: [Prospect] = []
        
        // Search by hashtags
        if !searchSettings.hashtags.isEmpty {
            searchProgress = 0.2
            let hashtagProspects = await searchByHashtags(
                hashtags: searchSettings.hashtags,
                limit: limit / 3
            )
            allProspects.append(contentsOf: hashtagProspects)
        }
        
        // Search by keywords
        if !searchSettings.keywords.isEmpty {
            searchProgress = 0.5
            let keywordProspects = await searchByKeywords(
                keywords: searchSettings.keywords,
                limit: limit / 3
            )
            allProspects.append(contentsOf: keywordProspects)
        }
        
        // Search by topics
        if !searchSettings.topics.isEmpty {
            searchProgress = 0.8
            let topicProspects = await searchByTopics(
                topics: searchSettings.topics,
                limit: limit / 3
            )
            allProspects.append(contentsOf: topicProspects)
        }
        
        // Score and filter prospects
        let scoredProspects = scoreProspects(allProspects)
        let filteredProspects = filterProspects(
            scoredProspects,
            minScore: searchSettings.minMatchScore
        )
        
        // Sort by match score
        let sortedProspects = filteredProspects.sorted { $0.matchScore > $1.matchScore }
        
        // Limit results
        let finalProspects = Array(sortedProspects.prefix(limit))
        
        searchProgress = 1.0
        foundProspects = finalProspects
        lastSearchDate = Date()
        isSearching = false
        
        return finalProspects
    }
    
    // MARK: - Search by Hashtags
    
    private func searchByHashtags(hashtags: [String], limit: Int) async -> [Prospect] {
        
        // Simulate API delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // TODO: Replace with actual social media API calls
        // For now, return mock data
        
        var prospects: [Prospect] = []
        
        for hashtag in hashtags.prefix(5) {
            let mockProspects = generateMockProspects(
                count: limit / hashtags.count,
                foundVia: .hashtag,
                searchTerm: hashtag
            )
            prospects.append(contentsOf: mockProspects)
        }
        
        return prospects
    }
    
    // MARK: - Search by Keywords
    
    private func searchByKeywords(keywords: [String], limit: Int) async -> [Prospect] {
        
        // Simulate API delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // TODO: Replace with actual social media API calls
        
        var prospects: [Prospect] = []
        
        for keyword in keywords.prefix(5) {
            let mockProspects = generateMockProspects(
                count: limit / keywords.count,
                foundVia: .keyword,
                searchTerm: keyword
            )
            prospects.append(contentsOf: mockProspects)
        }
        
        return prospects
    }
    
    // MARK: - Search by Topics
    
    private func searchByTopics(topics: [String], limit: Int) async -> [Prospect] {
        
        // Simulate API delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // TODO: Replace with actual social media API calls
        
        var prospects: [Prospect] = []
        
        for topic in topics.prefix(5) {
            let mockProspects = generateMockProspects(
                count: limit / topics.count,
                foundVia: .topic,
                searchTerm: topic
            )
            prospects.append(contentsOf: mockProspects)
        }
        
        return prospects
    }
    
    // MARK: - Score Prospects
    
    private func scoreProspects(_ prospects: [Prospect]) -> [Prospect] {
        
        return prospects.map { prospect in
            var scoredProspect = prospect
            scoredProspect.matchScore = calculateMatchScore(for: prospect)
            return scoredProspect
        }
    }
    
    private func calculateMatchScore(for prospect: Prospect) -> Int {
        
        var score = 50 // Base score
        
        // Recent activity boost
        if prospect.recentActivity != nil {
            score += 20
        }
        
        // Pain points mentioned
        score += min(prospect.painPoints.count * 10, 20)
        
        // Location match
        if let location = prospect.location,
           let filter = searchSettings.locationFilter,
           location.contains(filter.city) {
            score += 10
        }
        
        // Business name present
        if prospect.businessName != nil {
            score += 10
        }
        
        // Bio quality
        if let bio = prospect.bio, bio.count > 50 {
            score += 10
        }
        
        // Platform preference (LinkedIn higher for B2B)
        if prospect.platform == .linkedin {
            score += 5
        }
        
        // Random variance for demo
        score += Int.random(in: -10...10)
        
        return min(max(score, 0), 100)
    }
    
    // MARK: - Filter Prospects
    
    private func filterProspects(_ prospects: [Prospect], minScore: Int) -> [Prospect] {
        
        return prospects.filter { prospect in
            // Filter by score
            guard prospect.matchScore >= minScore else { return false }
            
            // Filter by location if set
            if let locationFilter = searchSettings.locationFilter,
               let prospectLocation = prospect.location {
                return prospectLocation.contains(locationFilter.city) ||
                       prospectLocation.contains(locationFilter.state)
            }
            
            return true
        }
    }
    
    // MARK: - Generate Mock Prospects (TEMPORARY)
    
    private func generateMockProspects(
        count: Int,
        foundVia: SearchMethod,
        searchTerm: String
    ) -> [Prospect] {
        
        let firstNames = ["John", "Sarah", "Mike", "Lisa", "David", "Emma", "Chris", "Jessica", "Tom", "Amy"]
        let lastNames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Martinez"]
        let businesses = ["Pizza Place", "Coffee Shop", "Restaurant", "Cafe", "Bistro", "Diner", "Eatery", "Kitchen", "Grill", "Bar"]
        let locations = ["Las Vegas, NV", "Henderson, NV", "North Las Vegas, NV", "Paradise, NV"]
        let platforms = SocialPlatform.allCases
        let painPoints = [
            "slow POS system",
            "order management issues",
            "inventory tracking problems",
            "booking system needed",
            "staffing challenges"
        ]
        
        var prospects: [Prospect] = []
        
        for i in 0..<count {
            let firstName = firstNames.randomElement()!
            let lastName = lastNames.randomElement()!
            let business = "\(firstName)'s \(businesses.randomElement()!)"
            let platform = platforms.randomElement()!
            
            let prospect = Prospect(
                name: "\(firstName) \(lastName)",
                businessName: business,
                platform: platform,
                profileURL: platform.buildURL(username: "\(firstName.lowercased())\(i)"),
                username: "@\(firstName.lowercased())\(i)",
                bio: "Owner of \(business). Passionate about food and service.",
                location: locations.randomElement()!,
                recentActivity: Bool.random() ? "Posted about \(searchTerm)" : nil,
                painPoints: [painPoints.randomElement()!],
                interests: [searchTerm],
                matchScore: 0, // Will be calculated
                foundVia: foundVia,
                tags: [searchTerm]
            )
            
            prospects.append(prospect)
        }
        
        return prospects
    }
    
    // MARK: - Update Settings
    
    func updateSearchSettings(_ settings: SearchSettings) {
        self.searchSettings = settings
    }
}
