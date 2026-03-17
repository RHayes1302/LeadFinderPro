//
//  Prospect.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Prospect Model

struct Prospect: Codable, Identifiable {
    let id: UUID
    var name: String
    var businessName: String?
    var platform: SocialPlatform
    var profileURL: String
    var username: String?
    var bio: String?
    var location: String?
    var recentActivity: String?
    var painPoints: [String]
    var interests: [String]
    var matchScore: Int // 0-100
    var foundVia: SearchMethod
    var foundDate: Date
    var status: ProspectStatus
    var tags: [String]
    var notes: String?
    var lastContactDate: Date?
    var responseDate: Date?
    var conversionDate: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        businessName: String? = nil,
        platform: SocialPlatform,
        profileURL: String,
        username: String? = nil,
        bio: String? = nil,
        location: String? = nil,
        recentActivity: String? = nil,
        painPoints: [String] = [],
        interests: [String] = [],
        matchScore: Int,
        foundVia: SearchMethod,
        foundDate: Date = Date(),
        status: ProspectStatus = .new,
        tags: [String] = [],
        notes: String? = nil,
        lastContactDate: Date? = nil,
        responseDate: Date? = nil,
        conversionDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.businessName = businessName
        self.platform = platform
        self.profileURL = profileURL
        self.username = username
        self.bio = bio
        self.location = location
        self.recentActivity = recentActivity
        self.painPoints = painPoints
        self.interests = interests
        self.matchScore = matchScore
        self.foundVia = foundVia
        self.foundDate = foundDate
        self.status = status
        self.tags = tags
        self.notes = notes
        self.lastContactDate = lastContactDate
        self.responseDate = responseDate
        self.conversionDate = conversionDate
    }
    
    var displayName: String {
        if let business = businessName {
            return "\(name) - \(business)"
        }
        return name
    }
    
    var daysAgo: Int {
        Calendar.current.dateComponents([.day], from: foundDate, to: Date()).day ?? 0
    }
    
    var isHotLead: Bool {
        matchScore >= 90
    }
    
    var needsFollowUp: Bool {
        guard status == .contacted, let lastContact = lastContactDate else { return false }
        let daysSinceContact = Calendar.current.dateComponents([.day], from: lastContact, to: Date()).day ?? 0
        return daysSinceContact >= 3
    }
}

// MARK: - Search Method

enum SearchMethod: String, Codable {
    case hashtag = "Hashtag"
    case keyword = "Keyword"
    case topic = "Topic"
    case location = "Location"
    case manual = "Manual"
    
    var icon: String {
        switch self {
        case .hashtag: return "number"
        case .keyword: return "text.magnifyingglass"
        case .topic: return "list.bullet"
        case .location: return "mappin.circle"
        case .manual: return "hand.point.up.left"
        }
    }
}

// MARK: - Prospect Status

enum ProspectStatus: String, Codable, CaseIterable {
    case new = "New"
    case contacted = "Contacted"
    case responded = "Responded"
    case interested = "Interested"
    case converted = "Converted"
    case notInterested = "Not Interested"
    case archived = "Archived"
    
    var icon: String {
        switch self {
        case .new: return "star.fill"
        case .contacted: return "paperplane.fill"
        case .responded: return "bubble.left.fill"
        case .interested: return "hand.thumbsup.fill"
        case .converted: return "checkmark.circle.fill"
        case .notInterested: return "xmark.circle.fill"
        case .archived: return "archivebox.fill"
        }
    }
    
    var color: String {
        switch self {
        case .new: return "blue"
        case .contacted: return "purple"
        case .responded: return "orange"
        case .interested: return "yellow"
        case .converted: return "green"
        case .notInterested: return "gray"
        case .archived: return "gray"
        }
    }
}
