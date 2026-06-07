//
//  JobService.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

/// Loads jobs from a bundled JSON file, with a simulated network delay.
final class JobService: JobServiceProtocol {

    // MARK: - Properties

    private let jsonFileName: String
    /// Simulated latency in seconds (default 0.8 s mimics a fast API response).
    private let simulatedDelay: Duration

    // MARK: - Init

    init(
        jsonFileName: String = "jobs",
        simulatedDelay: Duration = .milliseconds(800)
    ) {
        self.jsonFileName = jsonFileName
        self.simulatedDelay = simulatedDelay
    }

    // MARK: - JobServiceProtocol

    func fetchJobs() async throws -> [Job] {
        // Simulate network round-trip so the loading state is visible in the UI.
        try await Task.sleep(for: simulatedDelay)

        guard let url = Bundle.main.url(forResource: jsonFileName, withExtension: "json") else {
            throw JobServiceError.resourceNotFound
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let response = try decoder.decode(JobsResponse.self, from: data)
            return response.jobs
        } catch let decodingError as DecodingError {
            throw JobServiceError.decodingFailed(underlying: decodingError)
        }
    }

    func fetchJob(id: String) async throws -> Job {
        let allJobs = try await fetchJobs()
        guard let job = allJobs.first(where: { $0.id == id }) else {
            throw JobServiceError.jobNotFound(id: id)
        }
        return job
    }

    func searchJobs(query: String) async throws -> [Job] {
        // Simulate network round-trip for the search request.
        try await Task.sleep(for: simulatedDelay)

        guard let url = Bundle.main.url(forResource: jsonFileName, withExtension: "json") else {
            throw JobServiceError.resourceNotFound
        }

        do {
            let data = try Data(contentsOf: url)
            let response = try JSONDecoder().decode(JobsResponse.self, from: data)
            let lowercasedQuery = query.lowercased()
            return response.jobs.filter {
                $0.title.lowercased().contains(lowercasedQuery) ||
                $0.company.lowercased().contains(lowercasedQuery)
            }
        } catch let decodingError as DecodingError {
            throw JobServiceError.decodingFailed(underlying: decodingError)
        }
    }
}

