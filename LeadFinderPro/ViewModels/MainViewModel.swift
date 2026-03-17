//
//  MainViewModel.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation
import Combine

// MARK: - Main ViewModel

@MainActor
class MainViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var userProfile: UserProfile?
    @Published var products: [Product] = []
    @Published var socialProfiles: [SocialProfile] = []
    @Published var prospects: [Prospect] = []
    @Published var messages: [GeneratedMessage] = []
    @Published var searchSettings: SearchSettings = SearchSettings()
    @Published var productPerformance: [UUID: ProductPerformance] = [:]
    
    // MARK: - UI State
    
    @Published var isLoading = false
    @Published var isSearching = false
    @Published var showSetup = false
    @Published var activeTab = 0
    @Published var searchProgress: Double = 0.0
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    // MARK: - Daily Stats
    
    @Published var todayProspectsFound = 0
    @Published var todayMessagesSent = 0
    
    // MARK: - Services
    
    private let storageService = StorageService.shared
    private let aiMessageService = AIMessageService()
    private let prospectFinderService: ProspectFinderService
    
    // MARK: - Init
    
    init() {
        prospectFinderService = ProspectFinderService()
        loadAllData()
        checkIfSetupNeeded()
    }
    
    // MARK: - Setup Check
    
    private func checkIfSetupNeeded() {
        showSetup = userProfile == nil
    }
    
    // MARK: - Data Loading
    
    func loadAllData() {
        userProfile = storageService.loadUserProfile()
        products = storageService.loadProducts()
        socialProfiles = storageService.loadSocialProfiles()
        prospects = storageService.loadProspects()
        messages = storageService.loadMessages()
        productPerformance = storageService.loadProductPerformance()
        
        if let settings = storageService.loadSearchSettings() {
            searchSettings = settings
        }
        
        updateDailyStats()
    }
    
    // MARK: - Daily Stats
    
    private func updateDailyStats() {
        let today = Calendar.current.startOfDay(for: Date())
        
        todayProspectsFound = prospects.filter {
            Calendar.current.startOfDay(for: $0.foundDate) == today
        }.count
        
        todayMessagesSent = messages.filter {
            guard let sentDate = $0.sentDate else { return false }
            return Calendar.current.startOfDay(for: sentDate) == today
        }.count
    }
    
    // MARK: - User Profile Management
    
    func saveUserProfile(_ profile: UserProfile) {
        userProfile = profile
        storageService.saveUserProfile(profile)
        showSetup = false
        showSuccess("Profile saved successfully!")
    }
    
    func updateSettings(_ settings: UserSettings) {
        guard var profile = userProfile else { return }
        profile.settings.defaultMessageTone = settings.defaultMessageTone
        profile.settings.defaultCallToAction = settings.defaultCallToAction
        profile.settings.messageSignature = settings.messageSignature
        profile.settings.dailyProspectGoal = settings.dailyProspectGoal
        profile.settings.dailyMessageGoal = settings.dailyMessageGoal
        profile.settings.notificationsEnabled = settings.notificationsEnabled
        profile.settings.followUpReminderDays = settings.followUpReminderDays
        saveUserProfile(profile)
    }
    
    // MARK: - Product Management
    
    func addProduct(_ product: Product) {
        products.append(product)
        storageService.saveProducts(products)
        showSuccess("Product added successfully!")
    }
    
    func updateProduct(_ product: Product) {
        if let index = products.firstIndex(where: { $0.id == product.id }) {
            products[index] = product
            storageService.saveProducts(products)
            showSuccess("Product updated!")
        }
    }
    
    func deleteProduct(_ product: Product) {
        products.removeAll { $0.id == product.id }
        storageService.saveProducts(products)
    }
    
    // MARK: - Social Profile Management
    
    func addSocialProfile(_ profile: SocialProfile) {
        socialProfiles.append(profile)
        storageService.saveSocialProfiles(socialProfiles)
        showSuccess("\(profile.platform.rawValue) profile added!")
    }
    
    func updateSocialProfile(_ profile: SocialProfile) {
        if let index = socialProfiles.firstIndex(where: { $0.id == profile.id }) {
            socialProfiles[index] = profile
            storageService.saveSocialProfiles(socialProfiles)
        }
    }
    
    func deleteSocialProfile(_ profile: SocialProfile) {
        socialProfiles.removeAll { $0.id == profile.id }
        storageService.saveSocialProfiles(socialProfiles)
    }
    
    // MARK: - Search Settings
    
    func updateSearchSettings(_ settings: SearchSettings) {
        searchSettings = settings
        storageService.saveSearchSettings(settings)
        prospectFinderService.updateSearchSettings(settings)
        showSuccess("Search settings saved!")
    }
    
    func addHashtag(_ hashtag: String) {
        var cleanedTag = hashtag.trimmingCharacters(in: .whitespaces)
        if !cleanedTag.hasPrefix("#") {
            cleanedTag = "#\(cleanedTag)"
        }
        guard !searchSettings.hashtags.contains(cleanedTag) else { return }
        searchSettings.hashtags.append(cleanedTag)
        storageService.saveSearchSettings(searchSettings)
    }
    
    func removeHashtag(_ hashtag: String) {
        searchSettings.hashtags.removeAll { $0 == hashtag }
        storageService.saveSearchSettings(searchSettings)
    }
    
    func addKeyword(_ keyword: String) {
        let cleaned = keyword.trimmingCharacters(in: .whitespaces)
        guard !searchSettings.keywords.contains(cleaned) else { return }
        searchSettings.keywords.append(cleaned)
        storageService.saveSearchSettings(searchSettings)
    }
    
    func removeKeyword(_ keyword: String) {
        searchSettings.keywords.removeAll { $0 == keyword }
        storageService.saveSearchSettings(searchSettings)
    }
    
    func addTopic(_ topic: String) {
        let cleaned = topic.trimmingCharacters(in: .whitespaces)
        guard !searchSettings.topics.contains(cleaned) else { return }
        searchSettings.topics.append(cleaned)
        storageService.saveSearchSettings(searchSettings)
    }
    
    func removeTopic(_ topic: String) {
        searchSettings.topics.removeAll { $0 == topic }
        storageService.saveSearchSettings(searchSettings)
    }
    
    // MARK: - Prospect Management
    
    func findProspects() async {
        isSearching = true
        searchProgress = 0.0
        
        let newProspects = await prospectFinderService.findProspects(limit: 50)
        
        // Deduplicate
        let existingURLs = Set(prospects.map { $0.profileURL })
        let uniqueNewProspects = newProspects.filter { !existingURLs.contains($0.profileURL) }
        
        prospects.insert(contentsOf: uniqueNewProspects, at: 0)
        storageService.saveProspects(prospects)
        
        todayProspectsFound += uniqueNewProspects.count
        
        isSearching = false
        showSuccess("Found \(uniqueNewProspects.count) new prospects!")
    }
    
    func updateProspectStatus(_ prospectId: UUID, status: ProspectStatus) {
        if let index = prospects.firstIndex(where: { $0.id == prospectId }) {
            prospects[index].status = status
            
            if status == .contacted {
                prospects[index].lastContactDate = Date()
            } else if status == .responded {
                prospects[index].responseDate = Date()
            } else if status == .converted {
                prospects[index].conversionDate = Date()
            }
            
            storageService.saveProspects(prospects)
        }
    }
    
    func updateProspectNotes(_ prospectId: UUID, notes: String) {
        if let index = prospects.firstIndex(where: { $0.id == prospectId }) {
            prospects[index].notes = notes
            storageService.saveProspects(prospects)
        }
    }
    
    func addProspectManually(_ prospect: Prospect) {
        prospects.insert(prospect, at: 0)
        storageService.saveProspects(prospects)
        showSuccess("Prospect added!")
    }
    
    func deleteProspect(_ prospect: Prospect) {
        prospects.removeAll { $0.id == prospect.id }
        storageService.saveProspects(prospects)
    }
    
    func archiveProspect(_ prospect: Prospect) {
        updateProspectStatus(prospect.id, status: .archived)
    }
    
    // MARK: - Message Generation
    
    func generateMessage(
        for prospect: Prospect,
        promoting product: Product,
        withTone tone: MessageTone,
        template: MessageTemplate
    ) async -> GeneratedMessage? {
        
        return await aiMessageService.generateMessage(
            for: prospect,
            promoting: product,
            withTone: tone,
            template: template
        )
    }
    
    func saveMessage(_ message: GeneratedMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index] = message
        } else {
            messages.insert(message, at: 0)
        }
        storageService.saveMessages(messages)
    }
    
    func markMessageAsSent(_ messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].wasUsed = true
            messages[index].sentDate = Date()
            
            // Update prospect status
            let prospectId = messages[index].prospectId
            updateProspectStatus(prospectId, status: .contacted)
            
            // Update performance
            let productId = messages[index].productId
            updateProductPerformance(productId, action: .messageSent)
            
            storageService.saveMessages(messages)
            todayMessagesSent += 1
            updateDailyStats()
        }
    }
    
    func markResponseReceived(_ messageId: UUID, responseText: String) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].responseReceived = true
            messages[index].responseDate = Date()
            messages[index].responseText = responseText
            
            let prospectId = messages[index].prospectId
            updateProspectStatus(prospectId, status: .responded)
            
            let productId = messages[index].productId
            updateProductPerformance(productId, action: .responseReceived)
            
            storageService.saveMessages(messages)
        }
    }
    
    func markLinkClicked(_ messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].linkClicked = true
            messages[index].clickDate = Date()
            
            let productId = messages[index].productId
            updateProductPerformance(productId, action: .linkClicked)
            
            storageService.saveMessages(messages)
        }
    }
    
    func markConverted(_ messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].converted = true
            messages[index].conversionDate = Date()
            
            let prospectId = messages[index].prospectId
            updateProspectStatus(prospectId, status: .converted)
            
            let productId = messages[index].productId
            updateProductPerformance(productId, action: .converted)
            
            storageService.saveMessages(messages)
        }
    }
    
    // MARK: - Product Performance
    
    private enum PerformanceAction {
        case messageSent
        case responseReceived
        case linkClicked
        case converted
    }
    
    private func updateProductPerformance(_ productId: UUID, action: PerformanceAction) {
        var performance = productPerformance[productId] ?? ProductPerformance(productId: productId)
        
        switch action {
        case .messageSent:
            performance.messagesSent += 1
        case .responseReceived:
            performance.responses += 1
        case .linkClicked:
            performance.totalClicks += 1
        case .converted:
            performance.totalConversions += 1
        }
        
        performance.lastUpdated = Date()
        productPerformance[productId] = performance
        storageService.saveProductPerformance(productPerformance)
    }
    
    func getPerformance(for productId: UUID) -> ProductPerformance {
        return productPerformance[productId] ?? ProductPerformance(productId: productId)
    }
    
    // MARK: - Computed Analytics
    
    var totalProspectsFound: Int { prospects.count }
    
    var totalMessagesSent: Int {
        messages.filter { $0.wasUsed }.count
    }
    
    var totalResponses: Int {
        messages.filter { $0.responseReceived }.count
    }
    
    var totalConversions: Int {
        messages.filter { $0.converted }.count
    }
    
    var overallResponseRate: Double {
        guard totalMessagesSent > 0 else { return 0 }
        return (Double(totalResponses) / Double(totalMessagesSent)) * 100
    }
    
    var hotLeads: [Prospect] {
        prospects.filter { $0.isHotLead && $0.status == .new }
            .sorted { $0.matchScore > $1.matchScore }
    }
    
    var followUpsNeeded: [Prospect] {
        prospects.filter { $0.needsFollowUp }
    }
    
    var todayProspectGoalProgress: Double {
        guard let goal = userProfile?.settings.dailyProspectGoal, goal > 0 else { return 0 }
        return min(Double(todayProspectsFound) / Double(goal), 1.0)
    }
    
    var todayMessageGoalProgress: Double {
        guard let goal = userProfile?.settings.dailyMessageGoal, goal > 0 else { return 0 }
        return min(Double(todayMessagesSent) / Double(goal), 1.0)
    }
    
    var newProspectsCount: Int {
        prospects.filter { $0.status == .new }.count
    }
    
    var bestPerformingPlatform: SocialPlatform? {
        let platformMessages = Dictionary(grouping: messages.filter { $0.wasUsed }) { message -> SocialPlatform? in
            prospects.first(where: { $0.id == message.prospectId })?.platform
        }
        
        let platformResponseRates = platformMessages.compactMapValues { msgs -> Double in
            let sent = msgs.count
            let responded = msgs.filter { $0.responseReceived }.count
            guard sent > 0 else { return 0 }
            return Double(responded) / Double(sent)
        }
        
        return platformResponseRates
            .compactMap { (key, value) -> (SocialPlatform, Double)? in
                guard let platform = key else { return nil }
                return (platform, value)
            }
            .sorted { $0.1 > $1.1 }
            .first?.0
    }
    
    // MARK: - Helper Methods
    
    func showSuccess(_ message: String) {
        successMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.successMessage = nil
        }
    }
    
    func showError(_ message: String) {
        errorMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.errorMessage = nil
        }
    }
    
    func clearAllData() {
        storageService.clearAllData()
        userProfile = nil
        products = []
        socialProfiles = []
        prospects = []
        messages = []
        productPerformance = [:]
        searchSettings = SearchSettings()
        showSetup = true
    }
}
