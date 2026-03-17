//
//  AIMessageService.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - AI Message Generator Service

@MainActor
class AIMessageService: ObservableObject {

    @Published var isGenerating = false
    @Published var lastGeneratedMessage: GeneratedMessage?
    @Published var generationError: String?

    // MARK: - Current Context (needed for template generation)

    private var currentProspect: Prospect?
    private var currentProduct: Product?
    private var currentTone: MessageTone = .professional
    private var currentTemplate: MessageTemplate = .firstContact

    // MARK: - Generate Message

    func generateMessage(
        for prospect: Prospect,
        promoting product: Product,
        withTone tone: MessageTone,
        template: MessageTemplate
    ) async -> GeneratedMessage? {

        isGenerating = true
        generationError = nil

        // Store context for template generation
        currentProspect = prospect
        currentProduct = product
        currentTone = tone
        currentTemplate = template

        // Build personalization data
        let personalizationData = buildPersonalizationData(
            prospect: prospect,
            product: product
        )

        // Generate message using TrainerMatch AI templates
        let messageText = await generateAIMessage(
            prospect: prospect,
            product: product,
            tone: tone,
            template: template,
            personalizationData: personalizationData
        )

        guard !messageText.isEmpty else {
            generationError = "Failed to generate message. Please try again."
            isGenerating = false
            return nil
        }

        // Calculate quality score
        let qualityScore = calculateQualityScore(
            message: messageText,
            prospect: prospect,
            product: product
        )

        // Create message object
        let message = GeneratedMessage(
            prospectId: prospect.id,
            productId: product.id,
            messageText: messageText,
            tone: tone,
            template: template,
            personalizationData: personalizationData,
            qualityScore: qualityScore
        )

        lastGeneratedMessage = message
        isGenerating = false

        return message
    }

    // MARK: - AI Message Generation

    private func generateAIMessage(
        prospect: Prospect,
        product: Product,
        tone: MessageTone,
        template: MessageTemplate,
        personalizationData: [String: String]
    ) async -> String {

        // Call AI API with TrainerMatch templates
        let generatedText = await callAIAPI(
            prospect: prospect,
            product: product,
            tone: tone,
            template: template,
            personalizationData: personalizationData
        )

        // Post-process message
        let finalMessage = postProcessMessage(
            generatedText,
            personalizationData: personalizationData
        )

        return finalMessage
    }

    // MARK: - ✅ COMPLETE callAIAPI with TrainerMatch Templates
    // This is the main AI function that generates all messages
    // Uses TrainerMatchTemplates.swift to create personalized messages

    private func callAIAPI(
        prospect: Prospect,
        product: Product,
        tone: MessageTone,
        template: MessageTemplate,
        personalizationData: [String: String]
    ) async -> String {

        // Simulate AI processing delay (1.5 seconds)
        try? await Task.sleep(nanoseconds: 1_500_000_000)

        // ✅ Use TrainerMatch smart templates
        // This generates personalized messages based on:
        // - Who you're messaging (prospect info)
        // - What you're promoting (TrainerMatch.co)
        // - What tone to use (professional/friendly/direct)
        // - What template type (first contact, follow-up, etc.)

        let generatedMessage = TrainerMatchTemplates.getTemplate(
            prospect: prospect,
            product: product,
            tone: tone,
            template: template,
            personalizationData: personalizationData
        )

        return generatedMessage
    }

    // MARK: - Post-Process Message
    // Replaces any remaining placeholders with real data

    private func postProcessMessage(
        _ message: String,
        personalizationData: [String: String]
    ) -> String {

        var processedMessage = message

        // Replace any remaining personalization placeholders
        for (key, value) in personalizationData {
            processedMessage = processedMessage.replacingOccurrences(
                of: "[\(key)]",
                with: value
            )
        }

        // Clean up extra whitespace
        processedMessage = processedMessage
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Remove triple line breaks
        while processedMessage.contains("\n\n\n") {
            processedMessage = processedMessage
                .replacingOccurrences(of: "\n\n\n", with: "\n\n")
        }

        return processedMessage
    }

    // MARK: - Build Personalization Data
    // Extracts all relevant info to personalize messages

    private func buildPersonalizationData(
        prospect: Prospect,
        product: Product
    ) -> [String: String] {

        var data: [String: String] = [:]

        // Prospect data
        data["Name"] = prospect.name
        data["First Name"] = prospect.name.components(separatedBy: " ").first ?? prospect.name
        data["Business Name"] = prospect.businessName ?? prospect.name
        data["Location"] = prospect.location ?? "your area"
        data["Platform"] = prospect.platform.rawValue
        data["Username"] = prospect.username ?? ""

        // Extract pain point
        if let painPoint = prospect.painPoints.first {
            data["Pain Point"] = painPoint
        } else {
            data["Pain Point"] = "finding new clients consistently"
        }

        // Recent activity
        if let activity = prospect.recentActivity {
            data["Recent Activity"] = activity
        } else {
            data["Recent Activity"] = "your recent post"
        }

        // Product data - TrainerMatch specific
        data["Product Name"] = product.name
        data["Product URL"] = product.websiteURL
        data["Target Audience"] = product.targetAudience
        data["Call to Action"] = product.callToAction

        // Benefits
        data["Benefit 1"] = product.keyBenefits.indices.contains(0)
            ? product.keyBenefits[0]
            : "Get matched with local clients instantly"
        data["Benefit 2"] = product.keyBenefits.indices.contains(1)
            ? product.keyBenefits[1]
            : "Build a professional trainer profile"
        data["Benefit 3"] = product.keyBenefits.indices.contains(2)
            ? product.keyBenefits[2]
            : "Grow your fitness business online"

        // Industry
        if let industry = prospect.interests.first {
            data["Industry"] = industry
        } else {
            data["Industry"] = "fitness"
        }

        return data
    }

    // MARK: - Calculate Quality Score
    // Rates message quality from 0-100

    private func calculateQualityScore(
        message: String,
        prospect: Prospect,
        product: Product
    ) -> Int {

        var score = 50 // Base score

        // Check personalization - is their name included?
        let firstName = prospect.name.components(separatedBy: " ").first ?? prospect.name
        if message.contains(firstName) {
            score += 15
        }

        // Check business name mentioned
        if let business = prospect.businessName,
           message.contains(business) {
            score += 10
        }

        // Check pain points addressed
        for painPoint in prospect.painPoints {
            if message.lowercased().contains(painPoint.lowercased()) {
                score += 10
                break
            }
        }

        // Check product link included
        if message.contains("trainermatch.co") {
            score += 10
        }

        // Check for call-to-action
        if message.contains("?") ||
           message.lowercased().contains("free") ||
           message.lowercased().contains("check it out") {
            score += 10
        }

        // Check message length (ideal 3-6 sentences)
        let sentenceCount = message
            .components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .count
        if sentenceCount >= 3 && sentenceCount <= 8 {
            score += 5
        }

        // Platform appropriate
        switch prospect.platform {
        case .instagram:
            if message.contains("👋") || message.contains("💪") {
                score += 5
            }
        case .linkedin:
            if !message.contains("🔥") {
                score += 5 // More professional
            }
        default:
            score += 3
        }

        // Cap at 100
        return min(score, 100)
    }

    // MARK: - Regenerate Message
    // Called when user wants a different version

    func regenerateMessage(
        for prospect: Prospect,
        promoting product: Product,
        withTone tone: MessageTone,
        template: MessageTemplate
    ) async -> GeneratedMessage? {

        // Generate fresh message
        return await generateMessage(
            for: prospect,
            promoting: product,
            withTone: tone,
            template: template
        )
    }

    // MARK: - Get Quick Response
    // Suggests replies when prospects respond

    func getQuickResponse(
        for responseType: TrainerMatchTemplates.ResponseType
    ) -> String {
        return TrainerMatchTemplates.getQuickResponse(for: responseType)
    }

    // MARK: - Generate Bulk Messages
    // Generate messages for multiple prospects at once

    func generateBulkMessages(
        for prospects: [Prospect],
        promoting product: Product,
        withTone tone: MessageTone,
        template: MessageTemplate
    ) async -> [GeneratedMessage] {

        var messages: [GeneratedMessage] = []

        for prospect in prospects {
            if let message = await generateMessage(
                for: prospect,
                promoting: product,
                withTone: tone,
                template: template
            ) {
                messages.append(message)

                // Small delay between generations
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }

        return messages
    }
}
