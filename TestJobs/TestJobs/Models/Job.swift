//
//  Job.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

/// A value type representing a job posting.
struct Job: Identifiable, Codable, Equatable, Hashable {
    
    // MARK: - Properties
    
    let id: String
    let title: String
    let company: String
    let companyDescription: String
    let location: String
    let remote: Bool
    let employmentType: EmploymentType
    let salaryMin: Int
    let salaryMax: Int
    /// Currency symbol prefix, e.g. "$", "£", "€"
    let currency: String
    let description: String
    let requirements: [String]
    let benefits: [String]
    /// ISO 8601 date string, e.g. "2026-05-20T00:00:00Z"
    let postedDate: String
}

// MARK: - Nested Types
extension Job {
    enum EmploymentType: String, Codable, CaseIterable {
        case fullTime   = "Full-time"
        case partTime   = "Part-time"
        case contract   = "Contract"
        case internship = "Internship"
        case freelance  = "Freelance"
    }

    // MARK: - Computed Properties

    /// Formatted salary range string, e.g. "$120,000 – $160,000"
    var salaryRange: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let minStr = formatter.string(from: NSNumber(value: salaryMin)) ?? "\(salaryMin)"
        let maxStr = formatter.string(from: NSNumber(value: salaryMax)) ?? "\(salaryMax)"
        return "\(currency)\(minStr) – \(currency)\(maxStr)"
    }

    /// Human-readable posted date, e.g. "May 20, 2026"
    var formattedPostedDate: String {
        let iso = ISO8601DateFormatter()
        if let date = iso.date(from: postedDate) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .none
            return display.string(from: date)
        }
        return postedDate
    }

    /// Days since the job was posted, for display ("3 days ago", "Today", etc.)
    var timeAgoPosted: String {
        let iso = ISO8601DateFormatter()
        guard let date = iso.date(from: postedDate) else { return "Recently" }
        let days = Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
        switch days {
        case 0:        return "Today"
        case 1:        return "Yesterday"
        case 2...6:    return "\(days) days ago"
        case 7...13:   return "1 week ago"
        case 14...29:  return "\(days / 7) weeks ago"
        default:       return formattedPostedDate
        }
    }
}

// MARK: - Preview Helpers

extension Job {
    /// Sample on-site job used in SwiftUI previews.
    static var preview: Job {
        Job(
            id: "PREVIEW001",
            title: "Senior iOS Engineer",
            company: "Apple",
            companyDescription: "Apple designs consumer electronics, software, and services.",
            location: "Cupertino, CA",
            remote: false,
            employmentType: .fullTime,
            salaryMin: 165_000,
            salaryMax: 220_000,
            currency: "$",
            description: "Build the next generation of iOS features that reach billions of users.",
            requirements: ["5+ years Swift", "SwiftUI expertise", "MVVM experience"],
            benefits: ["Health Insurance", "401(k)", "RSU", "Gym", "Parental Leave"],
            postedDate: "2026-05-28T00:00:00Z"
        )
    }

    /// Sample remote job used in SwiftUI previews.
    static var previewRemote: Job {
        Job(
            id: "PREVIEW002",
            title: "React Native Developer",
            company: "Shopify",
            companyDescription: "Shopify powers commerce for millions of businesses.",
            location: "Ottawa, Canada",
            remote: true,
            employmentType: .fullTime,
            salaryMin: 110_000,
            salaryMax: 160_000,
            currency: "$",
            description: "Build high-performance cross-platform features for the Shopify mobile app.",
            requirements: ["3+ years React Native", "TypeScript", "GraphQL"],
            benefits: ["Remote Work", "Health Insurance", "RSU", "Learning Budget"],
            postedDate: "2026-06-02T00:00:00Z"
        )
    }
}
