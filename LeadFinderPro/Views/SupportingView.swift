//
//  SupportingView.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import SwiftUI

// MARK: - Setup View

struct SetupView: View {
    @ObservedObject var vm: MainViewModel
    @State private var step = 1
    @State private var fullName = ""
    @State private var businessName = ""
    @State private var email = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                // Logo & Title
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("Lead Finder Pro")
                        .font(.largeTitle)
                        .bold()
                    
                    Text("Your personal marketing assistant")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                // Form
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Name")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        TextField("Enter your full name", text: $fullName)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.name)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Business Name")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        TextField("Enter your business name", text: $businessName)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email Address")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        TextField("Enter your email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Get Started Button
                Button {
                    let profile = UserProfile(
                        fullName: fullName,
                        businessName: businessName,
                        email: email
                    )
                    vm.saveUserProfile(profile)
                } label: {
                    Text("Get Started 🚀")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            isValid ?
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            ) :
                            LinearGradient(
                                colors: [.gray],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                }
                .disabled(!isValid)
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("")
        }
    }
    
    private var isValid: Bool {
        !fullName.isEmpty && !businessName.isEmpty && !email.isEmpty
    }
}

// MARK: - Add Product View

struct AddProductView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var websiteURL = ""
    @State private var targetAudience = ""
    @State private var keyBenefits = ""
    @State private var callToAction = "Book a Free Demo"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Product Details") {
                    TextField("Product/Service Name", text: $name)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    TextField("Website URL", text: $websiteURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section("Targeting") {
                    TextField("Target Audience (e.g., Restaurant owners)", text: $targetAudience)
                    TextField("Key Benefits (comma separated)", text: $keyBenefits, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Call to Action") {
                    TextField("e.g., Book a Free Demo", text: $callToAction)
                }
            }
            .navigationTitle("Add Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let benefits = keyBenefits.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespaces)) }
                        let product = Product(
                            name: name,
                            description: description,
                            websiteURL: websiteURL,
                            targetAudience: targetAudience,
                            keyBenefits: benefits,
                            callToAction: callToAction
                        )
                        vm.addProduct(product)
                        dismiss()
                    }
                    .disabled(name.isEmpty || description.isEmpty || websiteURL.isEmpty)
                    .bold()
                }
            }
        }
    }
}

// MARK: - Edit Product View

struct EditProductView: View {
    let product: Product
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String
    @State private var description: String
    @State private var websiteURL: String
    @State private var targetAudience: String
    @State private var keyBenefits: String
    @State private var callToAction: String
    @State private var isActive: Bool
    
    init(product: Product, vm: MainViewModel) {
        self.product = product
        self.vm = vm
        _name = State(initialValue: product.name)
        _description = State(initialValue: product.description)
        _websiteURL = State(initialValue: product.websiteURL)
        _targetAudience = State(initialValue: product.targetAudience)
        _keyBenefits = State(initialValue: product.keyBenefits.joined(separator: ", "))
        _callToAction = State(initialValue: product.callToAction)
        _isActive = State(initialValue: product.isActive)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Product Details") {
                    TextField("Product/Service Name", text: $name)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    TextField("Website URL", text: $websiteURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section("Targeting") {
                    TextField("Target Audience", text: $targetAudience)
                    TextField("Key Benefits (comma separated)", text: $keyBenefits, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Call to Action") {
                    TextField("e.g., Book a Free Demo", text: $callToAction)
                }
                
                Section {
                    Toggle("Active", isOn: $isActive)
                }
            }
            .navigationTitle("Edit Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let benefits = keyBenefits.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespaces)) }
                        var updatedProduct = product
                        var updated = Product(
                            id: product.id,
                            name: name,
                            description: description,
                            websiteURL: websiteURL,
                            targetAudience: targetAudience,
                            keyBenefits: benefits,
                            callToAction: callToAction,
                            isActive: isActive
                        )
                        vm.updateProduct(updated)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}

// MARK: - Add Social Profile View

struct AddSocialProfileView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedPlatform: SocialPlatform = .instagram
    @State private var username = ""
    @State private var displayName = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Platform") {
                    Picker("Select Platform", selection: $selectedPlatform) {
                        ForEach(SocialPlatform.allCases, id: \.self) { platform in
                            Label(platform.rawValue, systemImage: platform.icon)
                                .tag(platform)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                
                Section("Profile Details") {
                    TextField("Username (e.g., @yourbusiness)", text: $username)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                    
                    TextField("Display Name", text: $displayName)
                }
                
                Section {
                    Text("Profile URL:")
                        .foregroundStyle(.secondary)
                    Text(selectedPlatform.buildURL(username: username))
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
            .navigationTitle("Add Social Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        let profile = SocialProfile(
                            platform: selectedPlatform,
                            username: username,
                            displayName: displayName.isEmpty ? username : displayName
                        )
                        vm.addSocialProfile(profile)
                        dismiss()
                    }
                    .disabled(username.isEmpty)
                    .bold()
                }
            }
        }
    }
}

// MARK: - Search Settings View

struct SearchSettingsView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    @State private var newHashtag = ""
    @State private var newKeyword = ""
    @State private var newTopic = ""
    @State private var city = ""
    @State private var state = ""
    
    var body: some View {
        NavigationStack {
            Form {
                // Hashtags
                Section {
                    ForEach(vm.searchSettings.hashtags, id: \.self) { hashtag in
                        HStack {
                            Text(hashtag)
                            Spacer()
                            Button {
                                vm.removeHashtag(hashtag)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("Add hashtag", text: $newHashtag)
                            .autocapitalization(.none)
                        Button("Add") {
                            if !newHashtag.isEmpty {
                                vm.addHashtag(newHashtag)
                                newHashtag = ""
                            }
                        }
                        .foregroundStyle(.purple)
                    }
                } header: {
                    Text("Hashtags")
                } footer: {
                    Text("Add hashtags to search (# will be added automatically)")
                }
                
                // Keywords
                Section {
                    ForEach(vm.searchSettings.keywords, id: \.self) { keyword in
                        HStack {
                            Text(keyword)
                            Spacer()
                            Button {
                                vm.removeKeyword(keyword)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("Add keyword", text: $newKeyword)
                        Button("Add") {
                            if !newKeyword.isEmpty {
                                vm.addKeyword(newKeyword)
                                newKeyword = ""
                            }
                        }
                        .foregroundStyle(.purple)
                    }
                } header: {
                    Text("Keywords")
                }
                
                // Topics
                Section {
                    ForEach(vm.searchSettings.topics, id: \.self) { topic in
                        HStack {
                            Text(topic)
                            Spacer()
                            Button {
                                vm.removeTopic(topic)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("Add topic", text: $newTopic)
                        Button("Add") {
                            if !newTopic.isEmpty {
                                vm.addTopic(newTopic)
                                newTopic = ""
                            }
                        }
                        .foregroundStyle(.purple)
                    }
                } header: {
                    Text("Topics")
                }
                
                // Location
                Section("Location Filter") {
                    TextField("City", text: $city)
                    TextField("State (e.g., NV)", text: $state)
                    
                    Button("Set Location") {
                        if !city.isEmpty && !state.isEmpty {
                            var settings = vm.searchSettings
                            settings.locationFilter = LocationFilter(city: city, state: state)
                            vm.updateSearchSettings(settings)
                        }
                    }
                    .foregroundStyle(.purple)
                }
            }
            .navigationTitle("Search Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .bold()
                }
            }
        }
    }
}

// MARK: - Additional Supporting Components

struct ToastView: View {
    let message: String
    let isSuccess: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(isSuccess ? .green : .red)
            Text(message)
                .font(.subheadline)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .cornerRadius(25)
        .shadow(color: .black.opacity(0.1), radius: 10)
    }
}

struct GoalProgressCard: View {
    let title: String
    let current: Int
    let goal: Int
    let progress: Double
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Spacer()
                Text("\(current)/\(goal)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Text("\(current)")
                .font(.title2)
                .bold()
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            ProgressView(value: progress)
                .tint(color)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct HotLeadCard: View {
    let prospect: Prospect
    @ObservedObject var vm: MainViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Score indicator
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 50, height: 50)
                VStack(spacing: 2) {
                    Text("\(prospect.matchScore)")
                        .font(.headline)
                        .bold()
                        .foregroundStyle(.orange)
                    Text("%")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(prospect.name)
                    .font(.headline)
                
                if let business = prospect.businessName {
                    Text(business)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                HStack(spacing: 8) {
                    Label(prospect.platform.rawValue, systemImage: prospect.platform.icon)
                        .font(.caption)
                        .foregroundStyle(.purple)
                    
                    if let location = prospect.location {
                        Text(location)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Button {
                vm.activeTab = 2
            } label: {
                Image(systemName: "square.and.pencil")
                    .foregroundStyle(.purple)
                    .padding(8)
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct FollowUpCard: View {
    let prospect: Prospect
    @ObservedObject var vm: MainViewModel
    
    var body: some View {
        HStack {
            Image(systemName: "clock.fill")
                .foregroundStyle(.orange)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(prospect.name)
                    .font(.subheadline)
                    .bold()
                if let lastContact = prospect.lastContactDate {
                    Text("Contacted \(lastContact, style: .relative) ago")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Button {
                vm.activeTab = 2
            } label: {
                Text("Follow Up")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.05))
        .cornerRadius(12)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title3)
            Text(value)
                .font(.title2)
                .bold()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct FilterChipView: View {
    let label: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.caption)
                Text("(\(count))")
                    .font(.caption2)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.purple : Color(.systemGray5))
            .foregroundStyle(isSelected ? .white : .primary)
            .cornerRadius(16)
        }
    }
}

struct ProspectRowView: View {
    let prospect: Prospect
    
    var body: some View {
        HStack(spacing: 12) {
            // Score circle
            ZStack {
                Circle()
                    .fill(scoreColor.opacity(0.2))
                    .frame(width: 44, height: 44)
                Text("\(prospect.matchScore)")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(scoreColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(prospect.name)
                        .font(.headline)
                    
                    if prospect.isHotLead {
                        Text("🔥")
                            .font(.caption)
                    }
                }
                
                if let business = prospect.businessName {
                    Text(business)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                HStack(spacing: 8) {
                    Label(prospect.platform.rawValue, systemImage: prospect.platform.icon)
                        .font(.caption2)
                        .foregroundStyle(.purple)
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    Label(prospect.foundVia.rawValue, systemImage: prospect.foundVia.icon)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Status badge
            VStack(alignment: .trailing, spacing: 4) {
                Text(prospect.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.15))
                    .foregroundStyle(statusColor)
                    .cornerRadius(8)
                
                Text(prospect.foundDate, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var scoreColor: Color {
        switch prospect.matchScore {
        case 90...100: return .green
        case 70...89: return .orange
        default: return .gray
        }
    }
    
    private var statusColor: Color {
        switch prospect.status {
        case .new: return .blue
        case .contacted: return .purple
        case .responded: return .orange
        case .interested: return .yellow
        case .converted: return .green
        case .notInterested, .archived: return .gray
        }
    }
}

struct AnalyticsCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title3)
            Text(value)
                .font(.title2)
                .bold()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct PlatformAnalyticsRow: View {
    let platform: SocialPlatform
    let prospects: Int
    let sent: Int
    let responses: Int
    
    var responseRate: Double {
        guard sent > 0 else { return 0 }
        return (Double(responses) / Double(sent)) * 100
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: platform.icon)
                    .foregroundStyle(.purple)
                Text(platform.rawValue)
                    .font(.headline)
                Spacer()
                Text(String(format: "%.1f%% response", responseRate))
                    .font(.caption)
                    .foregroundStyle(.green)
            }
            
            HStack(spacing: 16) {
                VStack(spacing: 2) {
                    Text("\(prospects)")
                        .font(.subheadline)
                        .bold()
                    Text("Prospects")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 2) {
                    Text("\(sent)")
                        .font(.subheadline)
                        .bold()
                    Text("Sent")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 2) {
                    Text("\(responses)")
                        .font(.subheadline)
                        .bold()
                    Text("Responses")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ProductAnalyticsRow: View {
    let product: Product
    let performance: ProductPerformance
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(product.name)
                .font(.headline)
            
            HStack(spacing: 16) {
                VStack(spacing: 2) {
                    Text("\(performance.messagesSent)")
                        .font(.subheadline).bold()
                    Text("Sent")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                VStack(spacing: 2) {
                    Text("\(performance.responses)")
                        .font(.subheadline).bold()
                    Text("Responses")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                VStack(spacing: 2) {
                    Text("\(performance.totalClicks)")
                        .font(.subheadline).bold()
                    Text("Clicks")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                VStack(spacing: 2) {
                    Text("\(performance.totalConversions)")
                        .font(.subheadline).bold()
                    Text("Converted")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct InsightRow: View {
    let icon: String
    let title: String
    let detail: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.purple)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .bold()
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct EmptyStateCard: View {
    let icon: String
    let message: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(.gray)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct SelectedProspectCard: View {
    let prospect: Prospect
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(prospect.name)
                    .font(.headline)
                Text(prospect.businessName ?? "Unknown Business")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label(prospect.platform.rawValue, systemImage: prospect.platform.icon)
                    .font(.caption2)
                    .foregroundStyle(.purple)
            }
            Spacer()
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.gray)
            }
        }
        .padding()
        .background(Color.purple.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.purple.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ProductSelectCard: View {
    let product: Product
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(product.targetAudience)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(product.websiteURL)
                        .font(.caption2)
                        .foregroundStyle(.blue)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .purple : .gray)
                    .font(.title3)
            }
            .padding()
            .background(isSelected ? Color.purple.opacity(0.05) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 1.5)
            )
        }
    }
}

struct ToneButton: View {
    let tone: MessageTone
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 4) {
                Image(systemName: tone.icon)
                    .font(.title3)
                Text(tone.rawValue.components(separatedBy: " ").first ?? "")
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.purple : Color(.systemGray6))
            .foregroundStyle(isSelected ? .white : .primary)
            .cornerRadius(10)
        }
    }
}

struct PlatformSendButton: View {
    let profile: SocialProfile
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: profile.platform.icon)
                Text(profile.platform.rawValue)
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray5))
            .cornerRadius(8)
        }
    }
}

// MARK: - Placeholder Views
// These views need to be created as additional files

struct AddProspectView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var businessName = ""
    @State private var platform: SocialPlatform = .instagram
    @State private var profileURL = ""
    @State private var location = ""
    @State private var recentActivity = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Prospect Details") {
                    TextField("Full Name", text: $name)
                    TextField("Business Name", text: $businessName)
                    TextField("Location", text: $location)
                }
                
                Section("Platform") {
                    Picker("Platform", selection: $platform) {
                        ForEach(SocialPlatform.allCases, id: \.self) { p in
                            Label(p.rawValue, systemImage: p.icon).tag(p)
                        }
                    }
                    TextField("Profile URL", text: $profileURL)
                        .autocapitalization(.none)
                }
                
                Section("Activity") {
                    TextField("Recent Post/Activity", text: $recentActivity, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle("Add Prospect")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        let prospect = Prospect(
                            name: name,
                            businessName: businessName.isEmpty ? nil : businessName,
                            platform: platform,
                            profileURL: profileURL.isEmpty ? platform.buildURL(username: name.lowercased()) : profileURL,
                            location: location.isEmpty ? nil : location,
                            recentActivity: recentActivity.isEmpty ? nil : recentActivity,
                            matchScore: 75,
                            foundVia: .manual
                        )
                        vm.addProspectManually(prospect)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                    .bold()
                }
            }
        }
    }
}

struct ProspectDetailView: View {
    let prospect: Prospect
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    @State private var notes: String
    
    init(prospect: Prospect, vm: MainViewModel) {
        self.prospect = prospect
        self.vm = vm
        _notes = State(initialValue: prospect.notes ?? "")
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(prospect.name)
                            .font(.title)
                            .bold()
                        if let business = prospect.businessName {
                            Text(business)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Label(prospect.platform.rawValue, systemImage: prospect.platform.icon)
                            if let location = prospect.location {
                                Label(location, systemImage: "mappin")
                            }
                        }
                        .font(.subheadline)
                        .foregroundStyle(.purple)
                    }
                    
                    // Match Score
                    HStack {
                        Text("Match Score:")
                            .font(.headline)
                        Spacer()
                        Text("\(prospect.matchScore)%")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(prospect.isHotLead ? .orange : .blue)
                    }
                    
                    // Recent Activity
                    if let activity = prospect.recentActivity {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recent Activity")
                                .font(.headline)
                            Text(activity)
                                .font(.body)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                    }
                    
                    // Status Changer
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Status")
                            .font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(ProspectStatus.allCases, id: \.self) { status in
                                    Button {
                                        vm.updateProspectStatus(prospect.id, status: status)
                                    } label: {
                                        Text(status.rawValue)
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(prospect.status == status ? Color.purple : Color(.systemGray5))
                                            .foregroundStyle(prospect.status == status ? .white : .primary)
                                            .cornerRadius(16)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                        TextEditor(text: $notes)
                            .frame(minHeight: 100)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        
                        Button("Save Notes") {
                            vm.updateProspectNotes(prospect.id, notes: notes)
                            vm.showSuccess("Notes saved!")
                        }
                        .foregroundStyle(.purple)
                    }
                    
                    // Message Button
                    Button {
                        vm.activeTab = 2
                        dismiss()
                    } label: {
                        Label("Generate Message for \(prospect.name)", systemImage: "wand.and.stars")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.purple, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                    }
                }
                .padding()
            }
            .navigationTitle("Prospect Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct SentMessagesView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.messages.filter { $0.wasUsed }) { message in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(vm.prospects.first(where: { $0.id == message.prospectId })?.name ?? "Unknown")
                                .font(.headline)
                            Spacer()
                            Text(message.status)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Text(message.messageText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                        
                        if let sentDate = message.sentDate {
                            Text("Sent \(sentDate, style: .relative) ago")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        
                        if message.wasUsed && !message.responseReceived {
                            HStack {
                                Button("Mark Responded") {
                                    vm.markResponseReceived(message.id, responseText: "")
                                }
                                .font(.caption)
                                .foregroundStyle(.orange)
                                
                                Button("Mark Converted") {
                                    vm.markConverted(message.id)
                                }
                                .font(.caption)
                                .foregroundStyle(.green)
                                
                                Button("Link Clicked") {
                                    vm.markLinkClicked(message.id)
                                }
                                .font(.caption)
                                .foregroundStyle(.blue)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Sent Messages (\(vm.messages.filter { $0.wasUsed }.count))")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct EditProfileView: View {
    @ObservedObject var vm: MainViewModel
    @Environment(\.dismiss) var dismiss
    @State private var fullName: String
    @State private var businessName: String
    @State private var email: String
    
    init(vm: MainViewModel) {
        self.vm = vm
        _fullName = State(initialValue: vm.userProfile?.fullName ?? "")
        _businessName = State(initialValue: vm.userProfile?.businessName ?? "")
        _email = State(initialValue: vm.userProfile?.email ?? "")
    }
    
    var body: some View {
        Form {
            Section("Personal Info") {
                TextField("Full Name", text: $fullName)
                TextField("Business Name", text: $businessName)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
        }
        .navigationTitle("Edit Profile")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    if var profile = vm.userProfile {
                        profile.fullName = fullName
                        profile.businessName = businessName
                        profile.email = email
                        vm.saveUserProfile(profile)
                        dismiss()
                    }
                }
                .bold()
            }
        }
    }
}

struct MessagePreferencesView: View {
    @ObservedObject var vm: MainViewModel
    @State private var dailyProspectGoal: Int
    @State private var dailyMessageGoal: Int
    @State private var selectedTone: MessageTone
    @State private var signature: String
    @State private var callToAction: String
    
    init(vm: MainViewModel) {
        self.vm = vm
        _dailyProspectGoal = State(initialValue: vm.userProfile?.settings.dailyProspectGoal ?? 50)
        _dailyMessageGoal = State(initialValue: vm.userProfile?.settings.dailyMessageGoal ?? 20)
        _selectedTone = State(initialValue: vm.userProfile?.settings.defaultMessageTone ?? .professional)
        _signature = State(initialValue: vm.userProfile?.settings.messageSignature ?? "Best regards")
        _callToAction = State(initialValue: vm.userProfile?.settings.defaultCallToAction ?? "Book a free demo")
    }
    
    var body: some View {
        Form {
            Section("Daily Goals") {
                Stepper("Prospects per day: \(dailyProspectGoal)", value: $dailyProspectGoal, in: 10...100, step: 10)
                Stepper("Messages per day: \(dailyMessageGoal)", value: $dailyMessageGoal, in: 5...50, step: 5)
            }
            
            Section("Message Style") {
                Picker("Default Tone", selection: $selectedTone) {
                    ForEach(MessageTone.allCases, id: \.self) { tone in
                        Text(tone.rawValue).tag(tone)
                    }
                }
                TextField("Call to Action", text: $callToAction)
                TextField("Message Signature", text: $signature)
            }
        }
        .navigationTitle("Message Preferences")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    let settings = UserSettings(
                        defaultMessageTone: selectedTone,
                        defaultCallToAction: callToAction,
                        messageSignature: signature,
                        dailyProspectGoal: dailyProspectGoal,
                        dailyMessageGoal: dailyMessageGoal
                    )
                    vm.updateSettings(settings)
                }
                .bold()
            }
        }
    }
}
