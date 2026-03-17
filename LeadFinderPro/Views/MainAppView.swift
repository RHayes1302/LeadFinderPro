//
//  MainAppView.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import SwiftUI

// MARK: - Main App Entry Point

struct MainAppView: View {
    @StateObject private var vm = MainViewModel()

    var body: some View {
        Group {
            if vm.showSetup {
                SetupView(vm: vm)
            } else {
                MainTabView(vm: vm)
            }
        }
        .overlay {
            if let success = vm.successMessage {
                VStack {
                    Spacer()
                    ToastView(message: success, isSuccess: true)
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: vm.successMessage)
            }

            if let error = vm.errorMessage {
                VStack {
                    Spacer()
                    ToastView(message: error, isSuccess: false)
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: vm.errorMessage)
            }
        }
    }
}

// MARK: - Main Tab View
// ✅ UPDATED - Added Quick Send ⚡ tab (Tab 3)
// DELETE the old MainTabView and use this one
// Also DELETE MainTabViewUpdate.swift - it is no longer needed

struct MainTabView: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        TabView(selection: $vm.activeTab) {

            // Tab 0 - Dashboard
            DashboardView(vm: vm)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(0)

            // Tab 1 - Prospects
            ProspectListView(vm: vm)
                .tabItem {
                    Label("Prospects", systemImage: "person.2.fill")
                }
                .badge(vm.newProspectsCount > 0 ? "\(vm.newProspectsCount)" : nil)
                .tag(1)

            // Tab 2 - ⚡ Quick Send (NEW - opens Instagram/Facebook DM directly)
            QuickSendView(vm: vm)
                .tabItem {
                    Label("Quick Send", systemImage: "bolt.fill")
                }
                .badge(vm.newProspectsCount > 0 ? "\(vm.newProspectsCount)" : nil)
                .tag(2)

            // Tab 3 - Message Generator
            MessageGeneratorView(vm: vm)
                .tabItem {
                    Label("Messages", systemImage: "bubble.left.and.bubble.right.fill")
                }
                .tag(3)

            // Tab 4 - Analytics
            AnalyticsView(vm: vm)
                .tabItem {
                    Label("Analytics", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(4)

            // Tab 5 - Settings
            SettingsView(vm: vm)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(5)
        }
        .accentColor(.purple)
    }
}

// MARK: - Dashboard View

struct DashboardView: View {
    @ObservedObject var vm: MainViewModel
    @State private var showingFindProspects = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    welcomeHeader
                    dailyGoalsSection
                    hotLeadsSection
                    quickStatsSection
                    followUpsSection
                    quickActionsSection
                }
                .padding()
            }
            .navigationTitle("Lead Finder Pro")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await vm.findProspects() }
                    } label: {
                        Label("Find Prospects", systemImage: "magnifyingglass.circle.fill")
                            .labelStyle(.iconOnly)
                            .font(.title2)
                            .foregroundStyle(.purple)
                    }
                    .disabled(vm.isSearching)
                }
            }
        }
    }

    // MARK: - Welcome Header

    private var welcomeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Good \(timeOfDay), \(vm.userProfile?.fullName.components(separatedBy: " ").first ?? "there")! 👋")
                    .font(.title2)
                    .bold()
                Text(vm.userProfile?.businessName ?? "")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if vm.isSearching {
                VStack(spacing: 4) {
                    ProgressView().scaleEffect(0.8)
                    Text("Searching...").font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.purple.opacity(0.8), .blue.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .foregroundStyle(.white)
        .cornerRadius(16)
    }

    // MARK: - Daily Goals

    private var dailyGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Progress").font(.title3).bold()
            HStack(spacing: 16) {
                GoalProgressCard(
                    title: "Prospects Found",
                    current: vm.todayProspectsFound,
                    goal: vm.userProfile?.settings.dailyProspectGoal ?? 50,
                    progress: vm.todayProspectGoalProgress,
                    icon: "person.fill.viewfinder",
                    color: .blue
                )
                GoalProgressCard(
                    title: "Messages Sent",
                    current: vm.todayMessagesSent,
                    goal: vm.userProfile?.settings.dailyMessageGoal ?? 20,
                    progress: vm.todayMessageGoalProgress,
                    icon: "paperplane.fill",
                    color: .green
                )
            }
        }
    }

    // MARK: - Hot Leads

    private var hotLeadsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🔥 Hot Leads").font(.title3).bold()
                Spacer()
                Text("\(vm.hotLeads.count) ready")
                    .font(.caption).foregroundStyle(.orange)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.orange.opacity(0.1)).cornerRadius(8)
            }

            if vm.hotLeads.isEmpty {
                EmptyStateCard(icon: "magnifyingglass", message: "Tap the search button to find hot leads!")
            } else {
                ForEach(vm.hotLeads.prefix(3)) { prospect in
                    HotLeadCard(prospect: prospect, vm: vm)
                }
                if vm.hotLeads.count > 3 {
                    Button {
                        vm.activeTab = 1
                    } label: {
                        Text("View all \(vm.hotLeads.count) hot leads →")
                            .font(.subheadline).foregroundStyle(.purple)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 8)
                    }
                }
            }
        }
    }

    // MARK: - Quick Stats

    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All-Time Stats").font(.title3).bold()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(title: "Total Prospects", value: "\(vm.totalProspectsFound)", icon: "person.2.fill", color: .blue)
                StatCard(title: "Messages Sent", value: "\(vm.totalMessagesSent)", icon: "paperplane.fill", color: .purple)
                StatCard(title: "Responses", value: "\(vm.totalResponses)", icon: "bubble.left.fill", color: .orange)
                StatCard(title: "Conversions", value: "\(vm.totalConversions)", icon: "checkmark.circle.fill", color: .green)
            }
        }
    }

    // MARK: - Follow-Ups

    private var followUpsSection: some View {
        Group {
            if !vm.followUpsNeeded.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("⏰ Follow-Ups Due").font(.title3).bold()
                        Spacer()
                        Text("\(vm.followUpsNeeded.count)")
                            .font(.caption).foregroundStyle(.red)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Color.red.opacity(0.1)).cornerRadius(8)
                    }
                    ForEach(vm.followUpsNeeded.prefix(3)) { prospect in
                        FollowUpCard(prospect: prospect, vm: vm)
                    }
                }
            }
        }
    }

    // MARK: - Quick Actions
    // ✅ UPDATED - Quick Send now points to tab 2

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions").font(.title3).bold()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionButton(title: "Find Prospects", icon: "magnifyingglass.circle.fill", color: .blue) {
                    Task { await vm.findProspects() }
                }
                QuickActionButton(title: "Quick Send ⚡", icon: "bolt.fill", color: .purple) {
                    vm.activeTab = 2
                }
                QuickActionButton(title: "View Analytics", icon: "chart.line.uptrend.xyaxis", color: .green) {
                    vm.activeTab = 4
                }
                QuickActionButton(title: "Add Prospect", icon: "person.badge.plus", color: .orange) {
                    vm.activeTab = 1
                }
            }
        }
    }

    private var timeOfDay: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Morning"
        case 12..<17: return "Afternoon"
        default: return "Evening"
        }
    }
}

// MARK: - Prospect List View

struct ProspectListView: View {
    @ObservedObject var vm: MainViewModel
    @State private var selectedStatus: ProspectStatus? = nil
    @State private var selectedPlatform: SocialPlatform? = nil
    @State private var showingAddProspect = false
    @State private var searchText = ""
    @State private var showingProspect: Prospect? = nil
    @State private var sortBy: SortOption = .matchScore

    enum SortOption: String, CaseIterable {
        case matchScore = "Match Score"
        case newest = "Newest"
        case name = "Name"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // ⚡ Quick add bar - always visible, add a trainer in 10 seconds
                QuickProspectBar(vm: vm)

                searchBar
                filterBar
                if filteredProspects.isEmpty {
                    emptyState
                } else {
                    prospectList
                }
            }
            .navigationTitle("Prospects (\(vm.prospects.count))")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Button {
                                sortBy = option
                            } label: {
                                Label(option.rawValue, systemImage: sortBy == option ? "checkmark" : "")
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle").foregroundStyle(.purple)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddProspect = true
                    } label: {
                        Image(systemName: "person.badge.plus").foregroundStyle(.purple)
                    }
                }
            }
            // ✅ Uses FastAddProspectView for full form with AI-boosting fields
            .sheet(isPresented: $showingAddProspect) { FastAddProspectView(vm: vm) }
            .sheet(item: $showingProspect) { prospect in ProspectDetailView(prospect: prospect, vm: vm) }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search prospects...", text: $searchText).autocorrectionDisabled()
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChipView(label: "All", count: vm.prospects.count, isSelected: selectedStatus == nil && selectedPlatform == nil) {
                    selectedStatus = nil; selectedPlatform = nil
                }
                Divider().frame(height: 24)
                ForEach(ProspectStatus.allCases, id: \.self) { status in
                    let count = vm.prospects.filter { $0.status == status }.count
                    if count > 0 {
                        FilterChipView(label: status.rawValue, count: count, isSelected: selectedStatus == status) {
                            selectedStatus = selectedStatus == status ? nil : status
                            selectedPlatform = nil
                        }
                    }
                }
                Divider().frame(height: 24)
                ForEach(SocialPlatform.allCases, id: \.self) { platform in
                    let count = vm.prospects.filter { $0.platform == platform }.count
                    if count > 0 {
                        FilterChipView(label: platform.rawValue, count: count, isSelected: selectedPlatform == platform) {
                            selectedPlatform = selectedPlatform == platform ? nil : platform
                            selectedStatus = nil
                        }
                    }
                }
            }
            .padding(.horizontal).padding(.vertical, 8)
        }
    }

    private var prospectList: some View {
        List {
            ForEach(filteredProspects) { prospect in
                ProspectRowView(prospect: prospect)
                    .onTapGesture { showingProspect = prospect }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) { vm.deleteProspect(prospect) } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        Button { vm.archiveProspect(prospect) } label: {
                            Label("Archive", systemImage: "archivebox")
                        }.tint(.gray)
                    }
                    .swipeActions(edge: .leading) {
                        Button { vm.updateProspectStatus(prospect.id, status: .contacted) } label: {
                            Label("Contacted", systemImage: "paperplane")
                        }.tint(.purple)
                    }
            }
        }
        .listStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "person.2.slash").font(.system(size: 60)).foregroundStyle(.gray)
            Text("No Prospects Found").font(.title2).bold()
            Text("Tap the search icon to find new prospects based on your hashtags and keywords")
                .font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center).padding(.horizontal, 40)
            Button {
                Task { await vm.findProspects() }
            } label: {
                Label("Find Prospects Now", systemImage: "magnifyingglass")
                    .font(.headline).foregroundStyle(.white).padding()
                    .background(Color.purple).cornerRadius(12)
            }
            Spacer()
        }
        .padding()
    }

    private var filteredProspects: [Prospect] {
        var filtered = vm.prospects
        if let status = selectedStatus { filtered = filtered.filter { $0.status == status } }
        if let platform = selectedPlatform { filtered = filtered.filter { $0.platform == platform } }
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                ($0.businessName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                ($0.location?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        switch sortBy {
        case .matchScore: filtered = filtered.sorted { $0.matchScore > $1.matchScore }
        case .newest: filtered = filtered.sorted { $0.foundDate > $1.foundDate }
        case .name: filtered = filtered.sorted { $0.name < $1.name }
        }
        return filtered
    }
}

// MARK: - Message Generator View

struct MessageGeneratorView: View {
    @ObservedObject var vm: MainViewModel
    @State private var selectedProspect: Prospect?
    @State private var selectedProduct: Product?
    @State private var selectedTone: MessageTone = .professional
    @State private var selectedTemplate: MessageTemplate = .firstContact
    @State private var generatedMessage: GeneratedMessage?
    @State private var isGenerating = false
    @State private var editedMessage = ""
    @State private var showingSentMessages = false

    private let deepLinkService = DeepLinkService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    prospectSelector
                    productSelector
                    messageSettings
                    generateButton
                    if let message = generatedMessage {
                        generatedMessageView(message)
                    }
                }
                .padding()
            }
            .navigationTitle("Message Generator")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingSentMessages = true } label: {
                        Label("Sent", systemImage: "clock.arrow.circlepath")
                    }
                }
            }
            .sheet(isPresented: $showingSentMessages) { SentMessagesView(vm: vm) }
        }
    }

    private var prospectSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Step 1: Select Prospect", systemImage: "1.circle.fill")
                .font(.headline).foregroundStyle(.blue)
            if let prospect = selectedProspect {
                SelectedProspectCard(prospect: prospect) {
                    selectedProspect = nil; generatedMessage = nil
                }
            } else {
                Menu {
                    ForEach(vm.prospects.filter { $0.status == .new }.prefix(20)) { prospect in
                        Button { selectedProspect = prospect } label: {
                            Text("\(prospect.name) - \(prospect.businessName ?? "Unknown")")
                        }
                    }
                } label: {
                    HStack {
                        Text("Choose a prospect...").foregroundStyle(.secondary)
                        Spacer()
                        Image(systemName: "chevron.down").foregroundStyle(.secondary)
                    }
                    .padding().background(Color(.systemGray6)).cornerRadius(12)
                }
            }
        }
    }

    private var productSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Step 2: What Are You Promoting?", systemImage: "2.circle.fill")
                .font(.headline).foregroundStyle(.purple)
            if vm.products.isEmpty {
                Text("No products added yet. Go to Settings to add your products.")
                    .font(.caption).foregroundStyle(.secondary)
                    .padding().background(Color(.systemGray6)).cornerRadius(12)
            } else {
                VStack(spacing: 8) {
                    ForEach(vm.products.filter { $0.isActive }) { product in
                        ProductSelectCard(product: product, isSelected: selectedProduct?.id == product.id) {
                            selectedProduct = product; generatedMessage = nil
                        }
                    }
                }
            }
        }
    }

    private var messageSettings: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Step 3: Message Style", systemImage: "3.circle.fill")
                .font(.headline).foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 8) {
                Text("Tone").font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    ForEach(MessageTone.allCases, id: \.self) { tone in
                        ToneButton(tone: tone, isSelected: selectedTone == tone) { selectedTone = tone }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Template Type").font(.subheadline).foregroundStyle(.secondary)
                Menu {
                    ForEach(MessageTemplate.allCases, id: \.self) { template in
                        Button { selectedTemplate = template } label: { Text(template.rawValue) }
                    }
                } label: {
                    HStack {
                        Label(selectedTemplate.rawValue, systemImage: "doc.text.fill").foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: "chevron.down").foregroundStyle(.secondary)
                    }
                    .padding().background(Color(.systemGray6)).cornerRadius(12)
                }
                Text(selectedTemplate.description).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var generateButton: some View {
        Button {
            guard let prospect = selectedProspect, let product = selectedProduct else { return }
            Task {
                isGenerating = true
                generatedMessage = await vm.generateMessage(for: prospect, promoting: product, withTone: selectedTone, template: selectedTemplate)
                if let message = generatedMessage { editedMessage = message.messageText; vm.saveMessage(message) }
                isGenerating = false
            }
        } label: {
            HStack {
                if isGenerating {
                    ProgressView().tint(.white)
                    Text("Generating...")
                } else {
                    Image(systemName: "wand.and.stars")
                    Text("Generate AI Message")
                }
            }
            .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding()
            .background(
                canGenerate
                ? LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing)
                : LinearGradient(colors: [.gray, .gray], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(14)
        }
        .disabled(!canGenerate || isGenerating)
    }

    private var canGenerate: Bool { selectedProspect != nil && selectedProduct != nil }

    private func generatedMessageView(_ message: GeneratedMessage) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Generated Message", systemImage: "sparkles").font(.headline)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow)
                    Text("\(message.qualityScore)%").font(.subheadline).bold()
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Color.yellow.opacity(0.1)).cornerRadius(8)
            }

            TextEditor(text: $editedMessage)
                .frame(minHeight: 200).padding()
                .background(Color(.systemGray6)).cornerRadius(12)

            // ✅ Platform send buttons now use DeepLinkService
            VStack(alignment: .leading, spacing: 8) {
                Text("Send via:").font(.subheadline).foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(vm.socialProfiles) { profile in
                            Button {
                                UIPasteboard.general.string = editedMessage
                                if let prospect = selectedProspect {
                                    deepLinkService.openDM(for: prospect)
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: profile.platform.icon)
                                    Text("Open \(profile.platform.rawValue) DM")
                                        .font(.caption)
                                }
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(Color(.systemGray5)).cornerRadius(8)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button {
                    guard let prospect = selectedProspect, let product = selectedProduct else { return }
                    Task {
                        isGenerating = true
                        generatedMessage = await vm.generateMessage(for: prospect, promoting: product, withTone: selectedTone, template: selectedTemplate)
                        if let newMessage = generatedMessage { editedMessage = newMessage.messageText; vm.saveMessage(newMessage) }
                        isGenerating = false
                    }
                } label: {
                    Label("Regenerate", systemImage: "arrow.clockwise").font(.subheadline).foregroundStyle(.purple)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.purple.opacity(0.1)).cornerRadius(8)
                }

                Button {
                    UIPasteboard.general.string = editedMessage
                    vm.showSuccess("Copied! Now paste in the DM.")
                } label: {
                    Label("Copy", systemImage: "doc.on.doc").font(.subheadline).foregroundStyle(.blue)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1)).cornerRadius(8)
                }

                Spacer()

                Button {
                    vm.markMessageAsSent(message.id)
                    if let prospectId = selectedProspect?.id {
                        vm.updateProspectStatus(prospectId, status: .contacted)
                    }
                    vm.showSuccess("Marked as sent!")
                    generatedMessage = nil
                    selectedProspect = nil
                } label: {
                    Label("Sent ✓", systemImage: "checkmark.circle.fill").font(.subheadline).bold().foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.green).cornerRadius(8)
                }
            }
        }
        .padding().background(Color(.systemBackground)).cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8)
    }
}

// MARK: - Analytics View

struct AnalyticsView: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    overallSection
                    platformSection
                    productSection
                    insightsSection
                }
                .padding()
            }
            .navigationTitle("Analytics")
        }
    }

    private var overallSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overall Performance").font(.title2).bold()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                AnalyticsCard(title: "Total Prospects", value: "\(vm.totalProspectsFound)", subtitle: "\(vm.todayProspectsFound) today", icon: "person.2.fill", color: .blue)
                AnalyticsCard(title: "Messages Sent", value: "\(vm.totalMessagesSent)", subtitle: "\(vm.todayMessagesSent) today", icon: "paperplane.fill", color: .purple)
                AnalyticsCard(title: "Response Rate", value: String(format: "%.1f%%", vm.overallResponseRate), subtitle: "\(vm.totalResponses) total", icon: "bubble.left.fill", color: .orange)
                AnalyticsCard(title: "Conversions", value: "\(vm.totalConversions)", subtitle: "Total converted", icon: "checkmark.circle.fill", color: .green)
            }
        }
    }

    private var platformSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Platform Performance").font(.title2).bold()
            ForEach(SocialPlatform.allCases, id: \.self) { platform in
                let platformProspects = vm.prospects.filter { $0.platform == platform }
                let platformMessages = vm.messages.filter { msg in
                    vm.prospects.first(where: { $0.id == msg.prospectId })?.platform == platform
                }
                if !platformProspects.isEmpty {
                    PlatformAnalyticsRow(
                        platform: platform,
                        prospects: platformProspects.count,
                        sent: platformMessages.filter { $0.wasUsed }.count,
                        responses: platformMessages.filter { $0.responseReceived }.count
                    )
                }
            }
        }
    }

    private var productSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Product Performance").font(.title2).bold()
            ForEach(vm.products) { product in
                ProductAnalyticsRow(product: product, performance: vm.getPerformance(for: product.id))
            }
        }
    }

    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("💡 Insights").font(.title2).bold()
            VStack(spacing: 12) {
                if let bestPlatform = vm.bestPerformingPlatform {
                    InsightRow(icon: bestPlatform.icon, title: "Best Platform", detail: "\(bestPlatform.rawValue) gets the most responses")
                }
                InsightRow(icon: "clock.fill", title: "Best Send Time", detail: "9 AM - 11 AM for highest engagement")
                InsightRow(icon: "star.fill", title: "Daily Goal", detail: "Send \(vm.userProfile?.settings.dailyMessageGoal ?? 20) messages per day")
                if vm.followUpsNeeded.count > 0 {
                    InsightRow(icon: "exclamationmark.circle.fill", title: "Action Needed", detail: "\(vm.followUpsNeeded.count) prospects need follow-up")
                }
            }
            .padding().background(Color(.systemGray6)).cornerRadius(12)
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @ObservedObject var vm: MainViewModel
    @State private var showingAddProduct = false
    @State private var showingAddSocialProfile = false
    @State private var showingEditProduct: Product? = nil
    @State private var showingSearchSettings = false
    @State private var showingClearConfirm = false

    var body: some View {
        NavigationStack {
            List {
                profileSection
                productsSection
                socialProfilesSection
                searchSettingsSection
                messagePreferencesSection
                dataSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingAddProduct) { AddProductView(vm: vm) }
            .sheet(isPresented: $showingAddSocialProfile) { AddSocialProfileView(vm: vm) }
            .sheet(item: $showingEditProduct) { product in EditProductView(product: product, vm: vm) }
            .sheet(isPresented: $showingSearchSettings) { SearchSettingsView(vm: vm) }
            .alert("Clear All Data", isPresented: $showingClearConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) { vm.clearAllData() }
            } message: {
                Text("This will delete all prospects, messages, and settings. This cannot be undone.")
            }
        }
    }

    private var profileSection: some View {
        Section("Your Profile") {
            if let profile = vm.userProfile {
                HStack {
                    Image(systemName: "person.circle.fill").font(.title).foregroundStyle(.purple)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profile.fullName).font(.headline)
                        Text(profile.businessName).font(.caption).foregroundStyle(.secondary)
                        Text(profile.email).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            }
            NavigationLink("Edit Profile") { EditProfileView(vm: vm) }
        }
    }

    private var productsSection: some View {
        Section {
            ForEach(vm.products) { product in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(product.name).font(.headline)
                        Text(product.targetAudience).font(.caption).foregroundStyle(.secondary)
                        Text(product.websiteURL).font(.caption2).foregroundStyle(.blue)
                    }
                    Spacer()
                    Button { showingEditProduct = product } label: {
                        Image(systemName: "pencil.circle").foregroundStyle(.purple)
                    }
                }
                .padding(.vertical, 4)
            }
            Button { showingAddProduct = true } label: {
                Label("Add Product/Service", systemImage: "plus.circle.fill").foregroundStyle(.purple)
            }
        } header: { Text("Your Products & Services") }
    }

    private var socialProfilesSection: some View {
        Section {
            ForEach(vm.socialProfiles) { profile in
                HStack(spacing: 12) {
                    Image(systemName: profile.platform.icon)
                        .foregroundStyle(colorFromString(profile.platform.color))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.platform.rawValue).font(.headline)
                        Text(profile.username).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Circle().fill(profile.isActive ? Color.green : Color.gray).frame(width: 8, height: 8)
                }
            }
            .onDelete { offsets in
                offsets.map { vm.socialProfiles[$0] }.forEach { vm.deleteSocialProfile($0) }
            }
            Button { showingAddSocialProfile = true } label: {
                Label("Add Social Profile", systemImage: "plus.circle.fill").foregroundStyle(.purple)
            }
        } header: { Text("Social Media Profiles") }
    }

    private var searchSettingsSection: some View {
        Section("Search Configuration") {
            HStack { Text("Hashtags"); Spacer(); Text("\(vm.searchSettings.hashtags.count) set").foregroundStyle(.secondary) }
            HStack { Text("Keywords"); Spacer(); Text("\(vm.searchSettings.keywords.count) set").foregroundStyle(.secondary) }
            HStack { Text("Topics"); Spacer(); Text("\(vm.searchSettings.topics.count) set").foregroundStyle(.secondary) }
            Button { showingSearchSettings = true } label: {
                Label("Edit Search Settings", systemImage: "magnifyingglass.circle").foregroundStyle(.purple)
            }
        }
    }

    private var messagePreferencesSection: some View {
        Section("Message Preferences") {
            HStack { Text("Daily Prospect Goal"); Spacer(); Text("\(vm.userProfile?.settings.dailyProspectGoal ?? 50)").foregroundStyle(.secondary) }
            HStack { Text("Daily Message Goal"); Spacer(); Text("\(vm.userProfile?.settings.dailyMessageGoal ?? 20)").foregroundStyle(.secondary) }
            HStack { Text("Default Tone"); Spacer(); Text(vm.userProfile?.settings.defaultMessageTone.rawValue ?? "Professional").foregroundStyle(.secondary) }
            NavigationLink("Edit Preferences") { MessagePreferencesView(vm: vm) }
        }
    }

    private var dataSection: some View {
        Section("Data Management") {
            HStack { Text("Total Prospects"); Spacer(); Text("\(vm.prospects.count)").foregroundStyle(.secondary) }
            HStack { Text("Total Messages"); Spacer(); Text("\(vm.messages.count)").foregroundStyle(.secondary) }
            Button(role: .destructive) { showingClearConfirm = true } label: {
                Label("Clear All Data", systemImage: "trash.fill")
            }
        }
    }

    private func colorFromString(_ hex: String) -> Color {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted))
        var int: UInt64 = 0
        scanner.scanHexInt64(&int)
        let r = Double((int & 0xff0000) >> 16) / 255.0
        let g = Double((int & 0xff00) >> 8) / 255.0
        let b = Double(int & 0xff) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}
