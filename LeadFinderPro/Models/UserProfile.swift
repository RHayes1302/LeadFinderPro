//
//  UserProfile.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - User Profile Model

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var fullName: String
    var businessName: String
    var email: String
    var phoneNumber: String?
    var createdDate: Date
    var settings: UserSettings
    
    init(
        id: UUID = UUID(),
        fullName: String,
        businessName: String,
        email: String,
        phoneNumber: String? = nil,
        createdDate: Date = Date(),
        settings: UserSettings = UserSettings()
    ) {
        self.id = id
        self.fullName = fullName
        self.businessName = businessName
        self.email = email
        self.phoneNumber = phoneNumber
        self.createdDate = createdDate
        self.settings = settings
    }
}

// MARK: - User Settings

struct UserSettings: Codable {
    var defaultMessageTone: MessageTone
    var defaultCallToAction: String
    var messageSignature: String
    var dailyProspectGoal: Int
    var dailyMessageGoal: Int
    var notificationsEnabled: Bool
    var followUpReminderDays: Int
    
    init(
        defaultMessageTone: MessageTone = .professional,
        defaultCallToAction: String = "Book a free demo",
        messageSignature: String = "Best regards",
        dailyProspectGoal: Int = 50,
        dailyMessageGoal: Int = 20,
        notificationsEnabled: Bool = true,
        followUpReminderDays: Int = 3
    ) {
        self.defaultMessageTone = defaultMessageTone
        self.defaultCallToAction = defaultCallToAction
        self.messageSignature = messageSignature
        self.dailyProspectGoal = dailyProspectGoal
        self.dailyMessageGoal = dailyMessageGoal
        self.notificationsEnabled = notificationsEnabled
        self.followUpReminderDays = followUpReminderDays
    }
}

// MARK: - Message Tone

enum MessageTone: String, Codable, CaseIterable {
    case professional = "Professional & Helpful"
    case friendly = "Friendly & Casual"
    case direct = "Direct & Sales-Focused"
    
    var icon: String {
        switch self {
        case .professional: return "briefcase.fill"
        case .friendly: return "hand.wave.fill"
        case .direct: return "bolt.fill"
        }
    }
}
