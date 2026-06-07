//
//  JobServiceProtocol.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

// MARK: - Protocol

/// Defines the contract for any type that can supply job data.
protocol JobServiceProtocol {
    /// Returns all available job listings.
    func fetchJobs() async throws -> [Job]
    /// Returns jobs whose title or company matches the given query string.
    func searchJobs(query: String) async throws -> [Job]
    /// Returns the job matching the given identifier.
    func fetchJob(id: String) async throws -> Job
}

// MARK: - Errors

/// Domain-specific errors thrown by job service implementations.
enum JobServiceError: LocalizedError {
    case resourceNotFound
    case decodingFailed(underlying: Error)
    case jobNotFound(id: String)

    var errorDescription: String? {
        switch self {
        case .resourceNotFound:
            return Strings.ServiceError.resourceNotFound
        case .decodingFailed(let error):
            return Strings.ServiceError.decodingFailed(error.localizedDescription)
        case .jobNotFound(let id):
            return Strings.ServiceError.jobNotFound(id: id)
        }
    }
}
