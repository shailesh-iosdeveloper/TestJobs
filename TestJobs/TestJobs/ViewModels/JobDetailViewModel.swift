//
//  JobDetailViewModel.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

/// ViewModel for the job detail screen.
///
/// Initialised with a pre-fetched `Job` so the detail view renders instantly
/// without a second network call.  An optional service reference allows
/// pull-to-refresh if needed.
@Observable
final class JobDetailViewModel {

    // MARK: - Observable State

    private(set) var job: Job
    private(set) var viewState: ViewState = .loaded

    // MARK: - Dependencies

    private let service: JobServiceProtocol?

    // MARK: - Init

    init(job: Job, service: JobServiceProtocol? = nil) {
        self.job = job
        self.service = service
    }

    // MARK: - Computed Presentation Properties

    /// Formatted salary range string, e.g. "$120,000 – $160,000"
    var formattedSalary: String { job.salaryRange }

    /// Human-readable posted date string, e.g. "May 20, 2026"
    var formattedPostedDate: String { job.formattedPostedDate }

    /// Relative time since posting, e.g. "3 days ago"
    var timeAgoPosted: String { job.timeAgoPosted }

    /// Location with optional remote indicator, e.g. "Austin, TX · Remote"
    var locationDisplay: String {
        job.remote ? "\(job.location) · Remote" : job.location
    }

    /// Employment type display string
    var employmentTypeDisplay: String { job.employmentType.rawValue }

    // MARK: - Actions

    /// Re-fetches the job from the service (e.g. on pull-to-refresh).
    func refreshJob() async {
        guard let service else { return }
        viewState = .loading
        do {
            job = try await service.fetchJob(id: job.id)
            viewState = .loaded
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }
}
