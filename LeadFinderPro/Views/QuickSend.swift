//
//  QuickSend.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import SwiftUI

// MARK: - Quick Send View
// The POWER screen - generate message + open DM in one smooth flow
// Designed for 1+ hour daily outreach sessions
// Goal: Send 40-60 messages per day efficiently

struct QuickSendView: View {
    @ObservedObject var vm: MainViewModel
    @State private var currentIndex = 0
    @State private var generatedMessage: GeneratedMessage?
    @State private var editedMessage = ""
    @State private var isGenerating = false
    @State private var selectedProduct: Product?
    @State private var selectedTone: MessageTone = .friendly
    @State private var selectedTemplate: MessageTemplate = .firstContact
    @State private var showingSessionSummary = false
    @State private var sessionStartTime = Date()
    @State private var sessionMessagesSent = 0
    @State private var sessionProspectsSkipped = 0
    @State private var messageCopied = false
    @State private var dmOpened = false

    private let deepLinkService = DeepLinkService.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                sessionProgressBar
                ScrollView {
                    VStack(spacing: 16) {
                        if let prospect = currentProspect {
                            prospectCard(prospect)
                            if generatedMessage == nil {
                                messageConfigurator
                            }
                            if let message = generatedMessage {
                                messageCard(message, prospect: prospect)
                            } else {
                                generateButton(prospect)
                            }
                        } else {
                            allDoneView
                        }
                    }
                    .padding()
                }
                if currentProspect != nil {
                    bottomActionBar
                }
            }
            .navigationTitle("Quick Send Mode ⚡")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSessionSummary = true
                    } label: {
                        Image(systemName: "chart.bar.fill")
                            .foregroundStyle(.purple)
                    }
                }
            }
            .sheet(isPresented: $showingSessionSummary) {
                SessionSummaryView(
                    sent: sessionMessagesSent,
                    skipped: sessionProspectsSkipped,
                    duration: sessionDuration,
                    vm: vm
                )
            }
            .onAppear {
                sessionStartTime = Date()
                selectedProduct = vm.products.first
                preloadMessage()
            }
        }
    }

    // MARK: - Session Progress Bar

    private var sessionProgressBar: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(.green).font(.caption)
                    Text("\(vm.todayMessagesSent + sessionMessagesSent) sent today")
                        .font(.caption).bold()
                }
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(.orange).font(.caption)
                    Text(sessionDuration)
                        .font(.caption).bold().monospacedDigit()
                }
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "person.fill.viewfinder")
                        .foregroundStyle(.blue).font(.caption)
                    Text("\(newProspects.count) remaining")
                        .font(.caption).bold()
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 4).cornerRadius(2)
                    Rectangle()
                        .fill(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * vm.todayMessageGoalProgress, height: 4)
                        .cornerRadius(2)
                        .animation(.spring(), value: vm.todayMessageGoalProgress)
                }
            }
            .frame(height: 4)
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .background(Color(.systemBackground))
        .overlay(Divider(), alignment: .bottom)
    }

    // MARK: - Prospect Card

    private func prospectCard(_ prospect: Prospect) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(scoreColor(prospect.matchScore).opacity(0.15))
                        .frame(width: 56, height: 56)
                    VStack(spacing: 1) {
                        Text("\(prospect.matchScore)")
                            .font(.headline).bold()
                            .foregroundStyle(scoreColor(prospect.matchScore))
                        Text("%").font(.caption2)
                            .foregroundStyle(scoreColor(prospect.matchScore))
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(prospect.name).font(.title3).bold()
                        if prospect.isHotLead {
                            Text("🔥 HOT")
                                .font(.caption2).bold()
                                .foregroundStyle(.orange)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.orange.opacity(0.15))
                                .cornerRadius(6)
                        }
                    }
                    if let business = prospect.businessName {
                        Text(business).font(.subheadline).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 10) {
                        Label(prospect.platform.rawValue, systemImage: prospect.platform.icon)
                            .font(.caption).foregroundStyle(.purple)
                        if let location = prospect.location {
                            Label(location, systemImage: "mappin")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                Spacer()
                Button {
                    deepLinkService.openProfile(for: prospect)
                } label: {
                    Image(systemName: "arrow.up.right.square")
                        .font(.title3).foregroundStyle(.blue)
                }
            }

            if let activity = prospect.recentActivity {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "quote.bubble.fill")
                        .foregroundStyle(.purple).font(.caption).padding(.top, 2)
                    Text(activity)
                        .font(.subheadline).foregroundStyle(.secondary).italic()
                }
                .padding(10)
                .background(Color.purple.opacity(0.05))
                .cornerRadius(8)
            }

            HStack(spacing: 6) {
                Image(systemName: prospect.foundVia.icon).font(.caption2).foregroundStyle(.secondary)
                Text("Found via \(prospect.foundVia.rawValue)").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Text("\(currentIndex + 1) of \(newProspects.count)").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    // MARK: - Message Configurator

    private var messageConfigurator: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Message Settings").font(.subheadline).bold().foregroundStyle(.secondary)

            if vm.products.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(vm.products.filter { $0.isActive }) { product in
                            Button {
                                selectedProduct = product
                                generatedMessage = nil
                            } label: {
                                Text(product.name).font(.caption).bold()
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(selectedProduct?.id == product.id ? Color.purple : Color(.systemGray5))
                                    .foregroundStyle(selectedProduct?.id == product.id ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                ForEach(MessageTone.allCases, id: \.self) { tone in
                    Button {
                        selectedTone = tone
                        generatedMessage = nil
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: tone.icon).font(.caption)
                            Text(tone.rawValue.components(separatedBy: " ").first ?? "").font(.caption)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(selectedTone == tone ? Color.blue : Color(.systemGray5))
                        .foregroundStyle(selectedTone == tone ? .white : .primary)
                        .cornerRadius(20)
                    }
                }
            }

            Menu {
                ForEach(MessageTemplate.allCases, id: \.self) { template in
                    Button { selectedTemplate = template; generatedMessage = nil } label: {
                        Label(template.rawValue, systemImage: "doc.text")
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "doc.text.fill").foregroundStyle(.orange).font(.caption)
                    Text(selectedTemplate.rawValue).font(.caption).foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.down").font(.caption).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color(.systemGray6)).cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(14)
    }

    // MARK: - Generate Button

    private func generateButton(_ prospect: Prospect) -> some View {
        Button {
            guard let product = selectedProduct else { return }
            Task {
                isGenerating = true
                generatedMessage = await vm.generateMessage(for: prospect, promoting: product, withTone: selectedTone, template: selectedTemplate)
                if let message = generatedMessage {
                    editedMessage = message.messageText
                    vm.saveMessage(message)
                }
                isGenerating = false
            }
        } label: {
            HStack(spacing: 10) {
                if isGenerating {
                    ProgressView().tint(.white).scaleEffect(0.9)
                    Text("Writing your message...").font(.headline)
                } else {
                    Image(systemName: "wand.and.stars").font(.headline)
                    Text("Generate AI Message").font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
            .cornerRadius(14)
        }
        .disabled(vm.products.isEmpty || isGenerating)
    }

    // MARK: - Message Card

    private func messageCard(_ message: GeneratedMessage, prospect: Prospect) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("AI Message Ready", systemImage: "sparkles")
                    .font(.subheadline).bold().foregroundStyle(.purple)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow).font(.caption)
                    Text("\(message.qualityScore)%").font(.caption).bold()
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Color.yellow.opacity(0.15)).cornerRadius(8)
            }

            TextEditor(text: $editedMessage)
                .font(.body)
                .frame(minHeight: 220)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.purple.opacity(0.2), lineWidth: 1))

            HStack {
                Text("\(editedMessage.count) characters").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                if messageCopied {
                    Label("Copied!", systemImage: "checkmark.circle.fill")
                        .font(.caption).foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                }
            }

            VStack(spacing: 10) {

                // ✅ MAIN BUTTON: Copy & Open DM directly
                Button {
                    UIPasteboard.general.string = editedMessage
                    withAnimation { messageCopied = true; dmOpened = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        withAnimation { messageCopied = false }
                    }
                    // Opens Instagram/Facebook DM screen directly
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        deepLinkService.openDM(for: prospect)
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "doc.on.clipboard.fill").font(.headline)
                        Text("Copy & Open \(prospect.platform.rawValue) DM")
                            .font(.headline).bold()
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(LinearGradient(colors: [.green, .teal], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(14)
                }

                // Shows after DM opened - mark as sent & load next
                if dmOpened {
                    Button {
                        markAsSentAndNext(message: message, prospect: prospect)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").font(.headline)
                            Text("✅ Message Sent! Load Next →").font(.headline).bold()
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(14)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(), value: dmOpened)
                }

                HStack(spacing: 12) {
                    Button {
                        guard let product = selectedProduct else { return }
                        Task {
                            isGenerating = true; dmOpened = false; messageCopied = false
                            generatedMessage = await vm.generateMessage(for: prospect, promoting: product, withTone: selectedTone, template: selectedTemplate)
                            if let m = generatedMessage { editedMessage = m.messageText; vm.saveMessage(m) }
                            isGenerating = false
                        }
                    } label: {
                        Label("Rewrite", systemImage: "arrow.clockwise").font(.subheadline).foregroundStyle(.purple)
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(Color.purple.opacity(0.08)).cornerRadius(10)
                    }

                    Button {
                        UIPasteboard.general.string = editedMessage
                        withAnimation { messageCopied = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation { messageCopied = false } }
                    } label: {
                        Label("Copy Only", systemImage: "doc.on.doc").font(.subheadline).foregroundStyle(.blue)
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(Color.blue.opacity(0.08)).cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    // MARK: - Bottom Action Bar

    private var bottomActionBar: some View {
        HStack(spacing: 0) {
            Button { skipProspect() } label: {
                VStack(spacing: 4) {
                    Image(systemName: "forward.fill").font(.title3)
                    Text("Skip").font(.caption).bold()
                }
                .foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            Divider().frame(height: 44)
            Button {
                if let prospect = currentProspect {
                    vm.updateProspectStatus(prospect.id, status: .notInterested)
                    nextProspect()
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "hand.thumbsdown.fill").font(.title3)
                    Text("Not Relevant").font(.caption).bold()
                }
                .foregroundStyle(.red).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            Divider().frame(height: 44)
            Button { showingSessionSummary = true } label: {
                VStack(spacing: 4) {
                    Image(systemName: "chart.bar.fill").font(.title3)
                    Text("Stats").font(.caption).bold()
                }
                .foregroundStyle(.blue).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
        }
        .background(Color(.systemBackground))
        .overlay(Divider(), alignment: .top)
    }

    // MARK: - All Done View

    private var allDoneView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundStyle(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
            Text("All Prospects Done! 🎉").font(.title).bold()
            HStack(spacing: 30) {
                VStack {
                    Text("\(sessionMessagesSent)").font(.title).bold().foregroundStyle(.green)
                    Text("Sent").font(.caption).foregroundStyle(.secondary)
                }
                VStack {
                    Text("\(sessionProspectsSkipped)").font(.title).bold().foregroundStyle(.orange)
                    Text("Skipped").font(.caption).foregroundStyle(.secondary)
                }
                VStack {
                    Text(sessionDuration).font(.title).bold().foregroundStyle(.blue)
                    Text("Time").font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding().background(Color(.systemGray6)).cornerRadius(16)
            Button {
                Task { await vm.findProspects() }
            } label: {
                Label("Find More Prospects", systemImage: "magnifyingglass.circle.fill")
                    .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding()
                    .background(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(14)
            }
            Spacer()
        }
        .padding()
    }

    // MARK: - Helpers

    private func markAsSentAndNext(message: GeneratedMessage, prospect: Prospect) {
        vm.markMessageAsSent(message.id)
        vm.updateProspectStatus(prospect.id, status: .contacted)
        sessionMessagesSent += 1
        nextProspect()
    }

    private func skipProspect() {
        sessionProspectsSkipped += 1
        nextProspect()
    }

    private func nextProspect() {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentIndex += 1
            generatedMessage = nil
            editedMessage = ""
            dmOpened = false
            messageCopied = false
        }
        preloadMessage()
    }

    private func preloadMessage() {
        guard let prospect = currentProspect, let product = selectedProduct else { return }
        Task {
            isGenerating = true
            generatedMessage = await vm.generateMessage(for: prospect, promoting: product, withTone: selectedTone, template: selectedTemplate)
            if let message = generatedMessage {
                editedMessage = message.messageText
                vm.saveMessage(message)
            }
            isGenerating = false
        }
    }

    private var currentProspect: Prospect? {
        let prospects = newProspects
        guard currentIndex < prospects.count else { return nil }
        return prospects[currentIndex]
    }

    private var newProspects: [Prospect] {
        vm.prospects.filter { $0.status == .new }.sorted { $0.matchScore > $1.matchScore }
    }

    private var sessionDuration: String {
        let elapsed = Int(Date().timeIntervalSince(sessionStartTime))
        let minutes = elapsed / 60
        let seconds = elapsed % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func scoreColor(_ score: Int) -> Color {
        switch score {
        case 90...100: return .green
        case 75...89: return .orange
        default: return .blue
        }
    }
}

// MARK: - Session Summary View

struct SessionSummaryView: View {
    let sent: Int
    let skipped: Int
    let duration: String
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                        Text("Session Complete!").font(.title2).bold()
                        Text("Here's how you did").font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.top)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        SessionStatCard(value: "\(sent)", label: "Messages Sent", icon: "paperplane.fill", color: .green)
                        SessionStatCard(value: "\(skipped)", label: "Skipped", icon: "forward.fill", color: .orange)
                        SessionStatCard(value: duration, label: "Session Time", icon: "clock.fill", color: .blue)
                        SessionStatCard(value: "\(vm.todayMessagesSent)", label: "Total Today", icon: "checkmark.circle.fill", color: .purple)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Daily Goal Progress").font(.headline)
                        let goal = vm.userProfile?.settings.dailyMessageGoal ?? 20
                        let progress = min(Double(vm.todayMessagesSent) / Double(goal), 1.0)
                        HStack {
                            Text("\(vm.todayMessagesSent) of \(goal) messages").font(.subheadline).foregroundStyle(.secondary)
                            Spacer()
                            Text("\(Int(progress * 100))%").font(.subheadline).bold().foregroundStyle(.purple)
                        }
                        ProgressView(value: progress).tint(.purple).scaleEffect(x: 1, y: 2)
                        if progress >= 1.0 {
                            Label("Daily goal achieved! Amazing work! 🎉", systemImage: "star.fill")
                                .font(.subheadline).foregroundStyle(.green)
                        }
                    }
                    .padding().background(Color(.systemGray6)).cornerRadius(14)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("📈 Weekly Projection").font(.headline)
                        VStack(spacing: 8) {
                            ProjectionRow(label: "Messages this week", value: "\(vm.todayMessagesSent * 7)")
                            ProjectionRow(label: "Expected responses (25%)", value: "\(Int(Double(vm.todayMessagesSent * 7) * 0.25))")
                            ProjectionRow(label: "Expected trainer signups (5%)", value: "\(max(1, Int(Double(vm.todayMessagesSent * 7) * 0.05)))")
                        }
                    }
                    .padding().background(Color(.systemGray6)).cornerRadius(14)
                }
                .padding()
            }
            .navigationTitle("Session Summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.bold()
                }
            }
        }
    }
}

struct SessionStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(color).font(.title3)
            Text(value).font(.title2).bold()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding().background(Color(.systemGray6)).cornerRadius(12)
    }
}

struct ProjectionRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).bold()
        }
    }
}
