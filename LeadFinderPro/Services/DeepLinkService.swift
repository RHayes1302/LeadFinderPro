//
//  DeepLinkService.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation
import UIKit

// MARK: - Deep Link Service
// Opens Instagram & Facebook directly to prospect's DM screen
// So you paste & send in ONE tap - no searching required

@MainActor
class DeepLinkService {

    static let shared = DeepLinkService()

    // MARK: - Open DM Directly

    /// Main function - opens the DM screen for a prospect
    /// Tries native app first, falls back to browser
    func openDM(for prospect: Prospect) {
        switch prospect.platform {
        case .instagram:
            openInstagramDM(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .facebook:
            openFacebookDM(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .linkedin:
            openLinkedInDM(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .twitter:
            openTwitterDM(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .tiktok:
            openTikTokProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        }
    }

    // MARK: - Open Profile (for viewing before messaging)

    func openProfile(for prospect: Prospect) {
        switch prospect.platform {
        case .instagram:
            openInstagramProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .facebook:
            openFacebookProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .linkedin:
            openLinkedInProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .twitter:
            openTwitterProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        case .tiktok:
            openTikTokProfile(username: prospect.username ?? extractUsername(from: prospect.profileURL))
        }
    }

    // MARK: - Instagram Deep Links

    private func openInstagramDM(username: String) {
        let cleanUsername = cleanUsername(username)

        // Try opening Instagram DM inbox first
        // Then fall back to profile (user taps Message from there)
        let appURLs = [
            "instagram://direct-message",         // Opens DM inbox
            "instagram://user?username=\(cleanUsername)" // Opens profile
        ]

        let webURL = "https://www.instagram.com/\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    private func openInstagramProfile(username: String) {
        let cleanUsername = cleanUsername(username)
        let appURL = "instagram://user?username=\(cleanUsername)"
        let webURL = "https://www.instagram.com/\(cleanUsername)"
        tryOpenURLs([appURL], fallback: webURL)
    }

    // MARK: - Facebook Deep Links

    private func openFacebookDM(username: String) {
        let cleanUsername = cleanUsername(username)

        // Facebook Messenger deep link
        let appURLs = [
            "fb-messenger://user/\(cleanUsername)",     // Opens Messenger DM
            "fb://profile/\(cleanUsername)",             // Opens FB profile
            "facebook://profile/\(cleanUsername)"        // Alternative
        ]

        let webURL = "https://www.facebook.com/\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    private func openFacebookProfile(username: String) {
        let cleanUsername = cleanUsername(username)
        let appURLs = [
            "fb://profile/\(cleanUsername)",
            "facebook://profile/\(cleanUsername)"
        ]
        let webURL = "https://www.facebook.com/\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    // MARK: - LinkedIn Deep Links

    private func openLinkedInDM(username: String) {
        let cleanUsername = cleanUsername(username)

        let appURLs = [
            "linkedin://messaging/compose?recipient=\(cleanUsername)",
            "linkedin://in/\(cleanUsername)"
        ]

        let webURL = "https://www.linkedin.com/in/\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    private func openLinkedInProfile(username: String) {
        let cleanUsername = cleanUsername(username)
        let appURL = "linkedin://in/\(cleanUsername)"
        let webURL = "https://www.linkedin.com/in/\(cleanUsername)"
        tryOpenURLs([appURL], fallback: webURL)
    }

    // MARK: - Twitter/X Deep Links

    private func openTwitterDM(username: String) {
        let cleanUsername = cleanUsername(username)

        let appURLs = [
            "twitter://messages/compose?recipient_id=\(cleanUsername)",
            "twitter://user?screen_name=\(cleanUsername)"
        ]

        let webURL = "https://www.twitter.com/\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    private func openTwitterProfile(username: String) {
        let cleanUsername = cleanUsername(username)
        let appURL = "twitter://user?screen_name=\(cleanUsername)"
        let webURL = "https://www.twitter.com/\(cleanUsername)"
        tryOpenURLs([appURL], fallback: webURL)
    }

    // MARK: - TikTok Deep Links

    private func openTikTokProfile(username: String) {
        let cleanUsername = cleanUsername(username)

        let appURLs = [
            "snssdk1233://user/profile/\(cleanUsername)",
            "tiktok://user/@\(cleanUsername)"
        ]

        let webURL = "https://www.tiktok.com/@\(cleanUsername)"
        tryOpenURLs(appURLs, fallback: webURL)
    }

    // MARK: - URL Opener Helper

    private func tryOpenURLs(_ appURLs: [String], fallback webURLString: String) {
        // Try each native app URL in order
        for urlString in appURLs {
            if let url = URL(string: urlString),
               UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                return
            }
        }

        // App not installed - open in Safari browser
        if let webURL = URL(string: webURLString) {
            UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
        }
    }

    // MARK: - Username Helpers

    private func cleanUsername(_ username: String) -> String {
        return username
            .replacingOccurrences(of: "@", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func extractUsername(from profileURL: String) -> String {
        // Extract username from URL like instagram.com/username
        let components = profileURL
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .replacingOccurrences(of: "www.", with: "")
            .components(separatedBy: "/")

        // Username is typically the last non-empty component
        return components
            .filter { !$0.isEmpty }
            .last ?? profileURL
    }

    // MARK: - Check If App Is Installed

    func isAppInstalled(for platform: SocialPlatform) -> Bool {
        switch platform {
        case .instagram:
            return canOpen("instagram://")
        case .facebook:
            return canOpen("fb://") || canOpen("facebook://")
        case .linkedin:
            return canOpen("linkedin://")
        case .twitter:
            return canOpen("twitter://")
        case .tiktok:
            return canOpen("snssdk1233://") || canOpen("tiktok://")
        }
    }

    private func canOpen(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }

    // MARK: - Get Action Label

    func actionLabel(for platform: SocialPlatform) -> String {
        let appInstalled = isAppInstalled(for: platform)
        switch platform {
        case .instagram:
            return appInstalled ? "Open Instagram DM" : "Open Instagram in Browser"
        case .facebook:
            return appInstalled ? "Open Messenger DM" : "Open Facebook in Browser"
        case .linkedin:
            return appInstalled ? "Open LinkedIn Message" : "Open LinkedIn in Browser"
        case .twitter:
            return appInstalled ? "Open Twitter DM" : "Open Twitter in Browser"
        case .tiktok:
            return appInstalled ? "Open TikTok Profile" : "Open TikTok in Browser"
        }
    }

    // MARK: - Get Action Icon

    func actionIcon(for platform: SocialPlatform) -> String {
        let appInstalled = isAppInstalled(for: platform)
        return appInstalled ? platform.icon : "safari"
    }
}
