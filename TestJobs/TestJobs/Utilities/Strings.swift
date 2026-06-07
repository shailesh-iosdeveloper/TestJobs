//
//  Strings.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

// MARK: - Strings

/// Central store for every user-facing static string in the app.
/// Organised by screen / component so callers stay readable:
/// `Strings.JobList.navigationTitle`, `Strings.Error.retryButton`, etc.
enum Strings {

    // MARK: Loading

    enum Loading {
        static let defaultMessage   = "Loading…"
        static let loadingJobs      = "Loading Jobs…"
    }

    // MARK: Empty State

    enum EmptyState {
        static let defaultActionTitle   = "Refresh"
        static let noJobsTitle          = "No Jobs Available"
        static let noJobsMessage        = "There are no open positions right now. Pull down to refresh."
        static let noResultsTitle       = "No Results"
        static func noResultsMessage(query: String) -> String {
            "No jobs match \"\(query)\". Try a different keyword."
        }
    }

    // MARK: Error

    enum Error {
        static let title        = "Something Went Wrong"
        static let retryButton  = "Try Again"
    }

    // MARK: Job List

    enum JobList {
        static let navigationTitle  = "Jobs"
        static let searchPrompt     = "Search by title or company"
        static func jobCount(_ count: Int) -> String { "\(count) jobs" }
    }

    // MARK: Job Detail

    enum JobDetail {
        static let salaryLabel          = "Salary"
        static let typeLabel            = "Type"
        static let locationLabel        = "Location"
        static let remoteValue          = "Remote"
        static let onSiteValue          = "On-site"
        static let aboutRoleTitle       = "About the Role"
        static let requirementsTitle    = "Requirements"
        static let benefitsTitle        = "Benefits"
        static func aboutCompany(_ name: String) -> String { "About \(name)" }
    }

    // MARK: Job Row

    enum JobRow {
        static let remoteLabel = "Remote"
    }

    // MARK: Service Errors

    enum ServiceError {
        static let resourceNotFound = "Could not locate the jobs data file. Please reinstall the app."
        static func decodingFailed(_ description: String) -> String {
            "Failed to read job data: \(description)"
        }
        static func jobNotFound(id: String) -> String {
            "No job found with ID \(id)."
        }
    }
}

// MARK: - Symbols

/// Central store for every SF Symbol name used in the app.
/// Keeps raw strings out of views and makes symbol refactoring trivial.
enum Symbols {
    static let briefcase            = "briefcase"
    static let briefcaseFill        = "briefcase.fill"
    static let exclamationTriangle  = "exclamationmark.triangle.fill"
    static let magnifyingGlass      = "magnifyingglass"
    static let mappinCircleFill     = "mappin.circle.fill"
    static let mappinAndEllipse     = "mappin.and.ellipse"
    static let calendar             = "calendar"
    static let dollarsignCircleFill = "dollarsign.circle.fill"
    static let houseFill            = "house.fill"
    static let buildingFill         = "building.2.fill"
    static let checkmarkCircleFill  = "checkmark.circle.fill"
    static let starFill             = "star.fill"
}
