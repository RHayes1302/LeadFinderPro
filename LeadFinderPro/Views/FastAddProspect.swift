//
//  FastAddProspect.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import SwiftUI

// MARK: - Fast Add Prospect View
// Designed to add a real trainer from Instagram/Facebook in under 10 seconds
// User finds trainer on Instagram, switches to app, enters just 2-3 fields, done

struct FastAddProspectView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss

    // MARK: - Only 3 required fields
    @State private var username = ""          // @handle from Instagram
    @State private var name = ""             // Their display name
    @State private var platform: SocialPlatform = .instagram
    
    // MARK: - Optional quick-fill fields
    @State private var businessName = ""
    @State private var recentPost = ""
    @State private var location = ""
    @State private var showOptionalFields = false
    @State private var saved = false

    // Auto-focus username field on appear
    @FocusState private var usernameFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Instructions banner
                    instructionsBanner

                    // Platform selector - big easy tap targets
                    platformSelector

                    // The 3 core fields
                    coreFields

                    // Optional fields toggle
                    optionalFieldsSection

                    // Save button
                    saveButton

                    // Tip at bottom
                    tipSection
                }
                .padding()
            }
            .navigationTitle("Add Trainer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save & Next") {
                        saveProspect()
                    }
                    .bold()
                    .disabled(!canSave)
                }
            }
            .onAppear {
                usernameFocused = true
            }
        }
    }

    // MARK: - Instructions Banner

    private var instructionsBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)
                .font(.title3)

            VStack(alignment: .leading, spacing: 4) {
                Text("Find a trainer on Instagram")
                    .font(.subheadline)
                    .bold()
                Text("Switch back here, enter their @username and name — done in 10 seconds!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Platform Selector

    private var platformSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Platform")
                .font(.subheadline)
                .bold()
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                ForEach(SocialPlatform.allCases, id: \.self) { p in
                    Button {
                        platform = p
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: p.icon)
                                .font(.title2)
                            Text(p.rawValue)
                                .font(.caption2)
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(platform == p ? Color.purple : Color(.systemGray6))
                        .foregroundStyle(platform == p ? .white : .primary)
                        .cornerRadius(12)
                    }
                }
            }
        }
    }

    // MARK: - Core Fields (just 3!)

    private var coreFields: some View {
        VStack(spacing: 14) {

            // Username - most important field
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("@Username")
                        .font(.subheadline)
                        .bold()
                    Text("Required")
                        .font(.caption2)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.purple)
                        .cornerRadius(4)
                }

                HStack {
                    Text("@")
                        .foregroundStyle(.secondary)
                        .font(.headline)
                    TextField("theirhandle", text: $username)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .font(.headline)
                        .focused($usernameFocused)
                        .submitLabel(.next)
                        .onChange(of: username) { newValue in
                            // Auto-strip @ if they type it
                            if newValue.hasPrefix("@") {
                                username = String(newValue.dropFirst())
                            }
                        }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(usernameFocused ? Color.purple : Color.clear, lineWidth: 2)
                )
            }

            // Name field
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Their Name")
                        .font(.subheadline)
                        .bold()
                    Text("Required")
                        .font(.caption2)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.purple)
                        .cornerRadius(4)
                }

                TextField("e.g. Sarah Johnson", text: $name)
                    .font(.headline)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .submitLabel(.done)
            }

            // Profile URL auto-generated preview
            if !username.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                        .foregroundStyle(.blue)
                        .font(.caption)
                    Text(platform.buildURL(username: username))
                        .font(.caption)
                        .foregroundStyle(.blue)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.05))
                .cornerRadius(8)
            }
        }
    }

    // MARK: - Optional Fields

    private var optionalFieldsSection: some View {
        VStack(spacing: 12) {

            Button {
                withAnimation(.spring()) {
                    showOptionalFields.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: showOptionalFields ? "chevron.up.circle.fill" : "chevron.down.circle")
                        .foregroundStyle(.purple)
                    Text(showOptionalFields ? "Hide extra details" : "Add extra details (improves AI message)")
                        .font(.subheadline)
                        .foregroundStyle(.purple)
                    Spacer()
                    Text("Optional")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            if showOptionalFields {
                VStack(spacing: 12) {

                    // Business/Gym name
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Business / Gym Name")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("e.g. Elite Fitness Studio", text: $businessName)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }

                    // Recent post or bio quote
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Recent Post or Bio (copy a line from their profile)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("e.g. Looking to grow my client base this year", text: $recentPost, axis: .vertical)
                            .lineLimit(2...4)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }

                    // Location
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Location (from their bio)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("e.g. Las Vegas, NV", text: $location)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(14)
    }

    // MARK: - Save Button

    private var saveButton: some View {
        VStack(spacing: 12) {

            // Save & Message Now
            Button {
                saveProspect()
                vm.activeTab = 2 // Go straight to Quick Send
                dismiss()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "bolt.fill")
                        .font(.headline)
                    Text("Save & Message Now ⚡")
                        .font(.headline)
                        .bold()
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    canSave
                    ? LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing)
                    : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(14)
            }
            .disabled(!canSave)

            // Save & Add Another
            Button {
                saveProspect()
                resetFields()
                usernameFocused = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.headline)
                    Text("Save & Add Another")
                        .font(.headline)
                }
                .foregroundStyle(.purple)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.purple.opacity(0.08))
                .cornerRadius(14)
            }
            .disabled(!canSave)
        }
    }

    // MARK: - Tip Section

    private var tipSection: some View {
        VStack(spacing: 8) {
            Text("💡 Pro Tips")
                .font(.subheadline)
                .bold()

            VStack(alignment: .leading, spacing: 6) {
                TipRow(number: "1", text: "Search #personaltrainer on Instagram")
                TipRow(number: "2", text: "Tap a trainer's profile")
                TipRow(number: "3", text: "Copy their @username")
                TipRow(number: "4", text: "Switch to this app & paste it")
                TipRow(number: "5", text: "Hit Save & Message Now ⚡")
                TipRow(number: "6", text: "You're back in Instagram sending in 10 sec!")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(14)
    }

    // MARK: - Helpers

    private var canSave: Bool {
        !username.trimmingCharacters(in: .whitespaces).isEmpty &&
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func saveProspect() {
        let cleanUsername = username.trimmingCharacters(in: .whitespaces)
        let cleanName = name.trimmingCharacters(in: .whitespaces)

        let prospect = Prospect(
            name: cleanName,
            businessName: businessName.isEmpty ? nil : businessName,
            platform: platform,
            profileURL: platform.buildURL(username: cleanUsername),
            username: cleanUsername,
            location: location.isEmpty ? nil : location,
            recentActivity: recentPost.isEmpty ? nil : recentPost,
            matchScore: calculateQuickScore(),
            foundVia: .manual
        )

        vm.addProspectManually(prospect)
        saved = true
    }

    private func calculateQuickScore() -> Int {
        var score = 70 // Base score for manually found prospects
        if !businessName.isEmpty { score += 10 }
        if !recentPost.isEmpty { score += 15 }
        if !location.isEmpty { score += 5 }
        return min(score, 100)
    }

    private func resetFields() {
        username = ""
        name = ""
        businessName = ""
        recentPost = ""
        location = ""
        showOptionalFields = false
        saved = false
    }
}

// MARK: - Tip Row

struct TipRow: View {
    let number: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Text(number)
                .font(.caption2)
                .bold()
                .foregroundStyle(.white)
                .frame(width: 18, height: 18)
                .background(Color.purple)
                .clipShape(Circle())

            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Quick Prospect Bar
// Compact version shown at top of ProspectListView for super fast entry
// Just username + name + platform, one tap to save

struct QuickProspectBar: View {
    @ObservedObject var vm: MainViewModel
    @State private var username = ""
    @State private var name = ""
    @State private var platform: SocialPlatform = .instagram
    @State private var showingFastAdd = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 8) {

            // One-line quick entry
            HStack(spacing: 8) {

                // Platform icon tap to switch
                Button {
                    // Cycle through platforms
                    let platforms = SocialPlatform.allCases
                    if let current = platforms.firstIndex(of: platform),
                       current + 1 < platforms.count {
                        platform = platforms[current + 1]
                    } else {
                        platform = platforms[0]
                    }
                } label: {
                    Image(systemName: platform.icon)
                        .font(.title3)
                        .foregroundStyle(.purple)
                        .frame(width: 36, height: 36)
                        .background(Color.purple.opacity(0.1))
                        .cornerRadius(8)
                }

                // Username
                TextField("@username", text: $username)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .font(.subheadline)
                    .focused($focused)
                    .onChange(of: username) { val in
                        if val.hasPrefix("@") { username = String(val.dropFirst()) }
                    }

                // Name
                TextField("Their name", text: $name)
                    .font(.subheadline)

                // Quick save button
                Button {
                    guard !username.isEmpty && !name.isEmpty else { return }
                    let prospect = Prospect(
                        name: name,
                        businessName: nil,
                        platform: platform,
                        profileURL: platform.buildURL(username: username),
                        username: username,
                        matchScore: 75,
                        foundVia: .manual
                    )
                    vm.addProspectManually(prospect)
                    username = ""
                    name = ""
                    focused = true
                    vm.showSuccess("✅ \(name) added!")
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            (!username.isEmpty && !name.isEmpty) ? .purple : .gray
                        )
                }
                .disabled(username.isEmpty || name.isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // Full form button
            Button {
                showingFastAdd = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "person.badge.plus")
                        .font(.caption)
                    Text("Full Add Form (better AI messages)")
                        .font(.caption)
                }
                .foregroundStyle(.purple)
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .overlay(Divider(), alignment: .bottom)
        .sheet(isPresented: $showingFastAdd) {
            FastAddProspectView(vm: vm)
        }
    }
}
