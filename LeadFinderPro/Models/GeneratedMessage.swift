//
//  GeneratedMessage.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - Generated Message Model

struct GeneratedMessage: Codable, Identifiable {
    let id: UUID
    let prospectId: UUID
    let productId: UUID
    var messageText: String
    var tone: MessageTone
    var template: MessageTemplate
    var personalizationData: [String: String]
    var qualityScore: Int // 0-100
    var generatedDate: Date
    var wasUsed: Bool
    var sentDate: Date?
    var responseReceived: Bool
    var responseDate: Date?
    var responseText: String?
    var linkClicked: Bool
    var clickDate: Date?
    var converted: Bool
    var conversionDate: Date?
    
    init(
        id: UUID = UUID(),
        prospectId: UUID,
        productId: UUID,
        messageText: String,
        tone: MessageTone,
        template: MessageTemplate,
        personalizationData: [String: String] = [:],
        qualityScore: Int = 0,
        generatedDate: Date = Date(),
        wasUsed: Bool = false,
        sentDate: Date? = nil,
        responseReceived: Bool = false,
        responseDate: Date? = nil,
        responseText: String? = nil,
        linkClicked: Bool = false,
        clickDate: Date? = nil,
        converted: Bool = false,
        conversionDate: Date? = nil
    ) {
        self.id = id
        self.prospectId = prospectId
        self.productId = productId
        self.messageText = messageText
        self.tone = tone
        self.template = template
        self.personalizationData = personalizationData
        self.qualityScore = qualityScore
        self.generatedDate = generatedDate
        self.wasUsed = wasUsed
        self.sentDate = sentDate
        self.responseReceived = responseReceived
        self.responseDate = responseDate
        self.responseText = responseText
        self.linkClicked = linkClicked
        self.clickDate = clickDate
        self.converted = converted
        self.conversionDate = conversionDate
    }
    
    var status: String {
        if converted { return "✅ Converted" }
        if linkClicked { return "🔗 Link Clicked" }
        if responseReceived { return "💬 Responded" }
        if wasUsed { return "📤 Sent" }
        return "📝 Draft"
    }
}

// MARK: - Message Template

enum MessageTemplate: String, Codable, CaseIterable {
    case firstContact = "First Contact"
    case commentResponse = "Comment Response"
    case followUp = "Follow-Up"
    case valueProp = "Value Proposition"
    case painPointSolution = "Pain Point Solution"
    case socialProof = "Social Proof"
    
    var description: String {
        switch self {
        case .firstContact: return "Initial outreach message"
        case .commentResponse: return "Reply to their post/comment"
        case .followUp: return "Follow-up after no response"
        case .valueProp: return "Lead with benefits"
        case .painPointSolution: return "Address their specific problem"
        case .socialProof: return "Show success stories"
        }
    }
}
