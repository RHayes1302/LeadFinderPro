//
//  TrainerMatchTemplates.swift
//  LeadFinderPro
//
//  Created by Ramone Hayes on 2/16/26.
//

import Foundation

// MARK: - TrainerMatch.co Message Templates
// ✅ CORRECT PRICING:
// CLIENTS:  FREE - Create profile, get matched, view trainers nearby
// TRAINERS: Low monthly fee - NO commission - Keep 100% of session fees
// TRAINER FEATURES: Private dashboard, progress tracking, photo reviews,
//                   weekly client reviews, one-tap video chat

struct TrainerMatchTemplates {

    // MARK: - App Link

    static let appLink = "trainermatch.co 🎯"

    // MARK: - Pricing & Feature Blocks
    // Reusable blocks used across all templates

    static let clientBenefits = """
TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button
"""

    static let trainerBenefits = """
Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions
"""

    static let closingLine = """
Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

    // MARK: - Get Template

    static func getTemplate(
        prospect: Prospect,
        product: Product,
        tone: MessageTone,
        template: MessageTemplate,
        personalizationData: [String: String]
    ) -> String {

        let message: String

        switch template {
        case .firstContact:
            message = firstContactTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        case .commentResponse:
            message = commentResponseTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        case .followUp:
            message = followUpTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        case .valueProp:
            message = valuePropTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        case .painPointSolution:
            message = painPointTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        case .socialProof:
            message = socialProofTemplate(
                prospect: prospect,
                tone: tone,
                data: personalizationData
            )
        }

        return adjustForPlatform(message, platform: prospect.platform)
    }

    // MARK: - First Contact Templates

    static func firstContactTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name
        let business = prospect.businessName ?? "your fitness business"

        switch tone {

        case .professional:
            return """
Hi \(name)! 👋

I came across your profile and was truly impressed by your dedication as a fitness professional.

I wanted to reach out because we built TrainerMatch.co with trainers like you in mind — a platform designed to connect certified personal trainers with clients who are actively searching for expert guidance in their area.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯

Best regards,
TrainerMatch Team
"""

        case .friendly:
            return """
Hey \(name)! 💪

Love what you're doing with \(business) — your content is absolutely 🔥

Quick question — are you always looking to bring in more clients? We built TrainerMatch.co to help incredible trainers like you get discovered by people who are actively searching for exactly what you offer!

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯

Would love to have you on the platform! 🙌
"""

        case .direct:
            return """
Hi \(name),

Looking to grow your client base and take your training business to the next level?

TrainerMatch.co connects certified personal trainers with motivated clients — trainers on our platform are consistently booking 5–10 new clients per month.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Comment Response Templates

    static func commentResponseTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name
        let recentActivity = prospect.recentActivity ?? "your recent post"

        switch tone {

        case .professional:
            return """
Hi \(name)!

I came across \(recentActivity) and wanted to reach out. Consistently attracting new clients is one of the greatest challenges facing fitness professionals today — and it's the exact reason we built TrainerMatch.co.

Our platform connects personal trainers with clients who are already searching for expert guidance in their area.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯

I'd be happy to answer any questions!
"""

        case .friendly:
            return """
Hey \(name)! 👋

I saw \(recentActivity) and had to reach out — so relatable! 😅

That's honestly why we created TrainerMatch.co. Instead of you chasing clients, they come straight to YOU. And because clients join completely FREE, there's always a growing pool of motivated people searching for trainers just like you!

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯💪
"""

        case .direct:
            return """
Hi \(name),

Noticed \(recentActivity). TrainerMatch.co was built to solve exactly that — clients come directly to you.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Follow-Up Templates

    static func followUpTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name

        switch tone {

        case .professional:
            return """
Hi \(name),

I wanted to follow up on my previous message regarding TrainerMatch.co.

I'll keep it brief — we currently have clients in your area actively searching for a personal trainer with no match yet. Your profile and expertise could be exactly what they're looking for.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯

Best regards,
TrainerMatch Team
"""

        case .friendly:
            return """
Hey \(name)! 👋

Just circling back about TrainerMatch.co — didn't want you to miss out!

We have clients in your area searching for a trainer RIGHT NOW with no match yet 👀 That could be you!

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯💪
"""

        case .direct:
            return """
Hi \(name),

Following up on TrainerMatch.co. Clients in your area are searching for trainers right now — don't leave that opportunity on the table.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Value Proposition Templates

    static func valuePropTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name
        let business = prospect.businessName ?? "your training business"

        switch tone {

        case .professional:
            return """
Hi \(name)!

I wanted to share an opportunity that could meaningfully impact \(business).

TrainerMatch.co is a platform built exclusively for fitness professionals — connecting certified personal trainers with motivated clients who are actively searching for expert guidance. Because clients join completely free, the demand on our platform grows every single day.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯

We'd love to have you on board!
"""

        case .friendly:
            return """
Hey \(name)! 💪

What if \(business) could run with a steady stream of clients coming directly to YOU?

That's exactly what TrainerMatch.co delivers! Since clients join completely FREE the platform keeps growing — meaning more people searching for trainers just like you every single day 🚀

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯🙌
"""

        case .direct:
            return """
Hi \(name),

Here is exactly why TrainerMatch.co works for serious fitness professionals:

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Free clients means massive demand. You keep every dollar you earn.

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Pain Point Templates

    static func painPointTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name
        let painPoint = prospect.painPoints.first ?? "finding new clients consistently"

        switch tone {

        case .professional:
            return """
Hi \(name),

I noticed you mentioned \(painPoint). This is one of the most common challenges facing personal trainers today — and it's the very reason we built TrainerMatch.co.

Our platform handles client acquisition for you, so you can focus entirely on what you do best: delivering exceptional results.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

        case .friendly:
            return """
Hey \(name)! 👋

Honestly, \(painPoint) is something SO many great trainers deal with — and it's completely unnecessary! 😤

That's why we created TrainerMatch.co. We were tired of watching talented trainers struggle to find clients when there are people out there genuinely desperate for professional guidance!

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

We handle the matching — you just show up and do what you love! 💪

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

        case .direct:
            return """
Hi \(name),

\(painPoint.capitalized) is a solvable problem. TrainerMatch.co solves it.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Clients come to you. You keep every dollar you earn.

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Social Proof Templates

    static func socialProofTemplate(
        prospect: Prospect,
        tone: MessageTone,
        data: [String: String]
    ) -> String {

        let name = prospect.name.components(separatedBy: " ").first ?? prospect.name

        switch tone {

        case .professional:
            return """
Hi \(name)!

I wanted to share what fitness professionals are saying about TrainerMatch.co:

"I booked 3 new clients in my very first week!" — Sarah M., CPT
"Finally, a platform built specifically for trainers." — Mike R., NASM
"My schedule was full within two weeks." — Jessica L., ACE

The results speak for themselves — and the platform is only getting stronger.

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

        case .friendly:
            return """
Hey \(name)! 💪

Check out what trainers are saying about TrainerMatch.co — it's getting real results! 🙌

"Booked 3 new clients my first week!" 🔥
"This platform is an absolute game changer!" 💯
"Clients are finally coming to ME!" ⚡

And here's why it works so well:

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

        case .direct:
            return """
Hi \(name),

The numbers don't lie:

📈 Trainers consistently booking 5–10 new clients per month
⭐ 4.9/5 trainer satisfaction rating
💰 Trainers keeping 100% of their session fees

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Platform Specific Adjustments

    static func adjustForPlatform(
        _ message: String,
        platform: SocialPlatform
    ) -> String {

        switch platform {

        case .instagram:
            return message
                .replacingOccurrences(of: "\n\n\n", with: "\n\n")

        case .linkedin:
            var cleaned = message
            let casualEmojis = ["🔥", "🙌", "⚡", "😤", "😅"]
            for emoji in casualEmojis {
                cleaned = cleaned.replacingOccurrences(of: emoji, with: "")
            }
            return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)

        case .facebook:
            return message

        case .twitter:
            if message.count > 280 {
                return String(message.prefix(277)) + "..."
            }
            return message

        case .tiktok:
            let lines = message.components(separatedBy: "\n")
            return lines.prefix(5).joined(separator: "\n")
        }
    }

    // MARK: - Quick Response Templates

    static func getQuickResponse(for responseType: ResponseType) -> String {
        switch responseType {

        case .interested:
            return """
That's fantastic — welcome to TrainerMatch! 🎉

Here's how to get your profile live in just 5 minutes:

1. Visit trainermatch.co
2. Click "List as Trainer"
3. Add your certifications & specialty
4. Upload a professional profile photo
5. Set your location & availability

Once your profile is live you'll start appearing in client searches immediately — and you'll have full access to your private trainer dashboard to manage progress, deliver weekly reviews, and connect with online clients via video chat with just one tap.

Any questions at all, don't hesitate to reach out! 💪
trainermatch.co 🎯
"""

        case .wantMoreInfo:
            return """
Absolutely — here's exactly how TrainerMatch.co works:

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Because clients join at no cost, demand on the platform grows continuously. You invest one low monthly fee and gain access to unlimited client matches, powerful management tools, and zero commission on everything you earn — ever.

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""

        case .notInterested:
            return """
Absolutely no worries — I completely understand! 😊

If circumstances change or you know a fellow trainer who might benefit, the door is always open:
trainermatch.co 🎯

Keep doing incredible work — your clients are lucky to have you! 💪
"""

        case .askAboutCost:
            return """
Great question — here's the full breakdown:

TrainerMatch.co is completely FREE for clients to:
✅ Create a profile
✅ Get matched with Trainers
✅ View Trainers Near you at the click of a button

Trainers receive the ultimate package for a low monthly fee:
✅ No commission. No catch.
✅ Keep 100% of your session fees
✅ Private trainer dashboard to track client progress
✅ Provide weekly progress reviews using client photo uploads
✅ One-tap video chat for seamless online client sessions

Trainers pay one straightforward low monthly subscription — nothing more. No hidden fees, no commission on sessions, no percentage of your earnings taken. Ever. Everything you make is yours to keep.

Expand your business reach with TrainerMatch today.
trainermatch.co 🎯
"""
        }
    }

    // MARK: - Response Types

    enum ResponseType {
        case interested
        case wantMoreInfo
        case notInterested
        case askAboutCost
    }
}
