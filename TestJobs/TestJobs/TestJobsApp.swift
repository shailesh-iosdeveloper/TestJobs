//
//  TestJobsApp.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

@main
struct TestJobsApp: App {

    /// Production service instance — swap for a mock in unit tests via `JobListView(service:)`.
    private let jobService: JobServiceProtocol = JobService()

    var body: some Scene {
        WindowGroup {
            JobListView(service: jobService)
        }
    }
}
