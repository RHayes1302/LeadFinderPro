//
//  ProductService.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Product/Service Model

struct Product: Codable, Identifiable {
    let id: UUID
    var name: String
    var description: String
    var websiteURL: String
    var targetAudience: String
    var keyBenefits: [String]
    var callToAction: String
    var isActive: Bool
    var trackingLink: String
    var createdDate: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        websiteURL: String,
        targetAudience: String,
        keyBenefits: [String] = [],
        callToAction: String = "Learn More",
        isActive: Bool = true,
        trackingLink: String = "",
        createdDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.websiteURL = websiteURL
        self.targetAudience = targetAudience
        self.keyBenefits = keyBenefits
        self.callToAction = callToAction
        self.isActive = isActive
        self.trackingLink = trackingLink.isEmpty ? websiteURL : trackingLink
        self.createdDate = createdDate
    }
    
    var displayBenefits: String {
        keyBenefits.prefix(3).joined(separator: " • ")
    }
}

// MARK: - Product Performance

struct ProductPerformance: Codable {
    let productId: UUID
    var totalClicks: Int = 0
    var totalConversions: Int = 0
    var messagesSent: Int = 0
    var responses: Int = 0
    var lastUpdated: Date = Date()
    
    var conversionRate: Double {
        guard totalClicks > 0 else { return 0 }
        return (Double(totalConversions) / Double(totalClicks)) * 100
    }
    
    var responseRate: Double {
        guard messagesSent > 0 else { return 0 }
        return (Double(responses) / Double(messagesSent)) * 100
    }
}
