//
//  SocialProfile.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Social Media Profile

struct SocialProfile: Codable, Identifiable {
    let id: UUID
    var platform: SocialPlatform
    var username: String
    var displayName: String
    var profileURL: String
    var bio: String?
    var followerCount: Int?
    var isActive: Bool
    var addedDate: Date
    
    init(
        id: UUID = UUID(),
        platform: SocialPlatform,
        username: String,
        displayName: String,
        profileURL: String = "",
        bio: String? = nil,
        followerCount: Int? = nil,
        isActive: Bool = true,
        addedDate: Date = Date()
    ) {
        self.id = id
        self.platform = platform
        self.username = username
        self.displayName = displayName
        self.profileURL = profileURL.isEmpty ? platform.buildURL(username: username) : profileURL
        self.bio = bio
        self.followerCount = followerCount
        self.isActive = isActive
        self.addedDate = addedDate
    }
}

// MARK: - Social Platform

enum SocialPlatform: String, Codable, CaseIterable {
    case instagram = "Instagram"
    case linkedin = "LinkedIn"
    case facebook = "Facebook"
    case twitter = "Twitter/X"
    case tiktok = "TikTok"
    
    var icon: String {
        switch self {
        case .instagram: return "camera.fill"
        case .linkedin: return "briefcase.fill"
        case .facebook: return "f.circle.fill"
        case .twitter: return "bird.fill"
        case .tiktok: return "music.note"
        }
    }
    
    var color: String {
        switch self {
        case .instagram: return "#E4405F"
        case .linkedin: return "#0A66C2"
        case .facebook: return "#1877F2"
        case .twitter: return "#1DA1F2"
        case .tiktok: return "#000000"
        }
    }
    
    func buildURL(username: String) -> String {
        let cleanUsername = username.replacingOccurrences(of: "@", with: "")
        switch self {
        case .instagram: return "https://instagram.com/\(cleanUsername)"
        case .linkedin: return "https://linkedin.com/in/\(cleanUsername)"
        case .facebook: return "https://facebook.com/\(cleanUsername)"
        case .twitter: return "https://twitter.com/\(cleanUsername)"
        case .tiktok: return "https://tiktok.com/@\(cleanUsername)"
        }
    }
}
