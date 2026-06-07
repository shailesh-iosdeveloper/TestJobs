//
//  JobsResponse.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation

/// Wrapper that mirrors the top-level JSON structure `{ "jobs": [...] }`.
/// Used by `JobService` to decode the bundled `jobs.json` resource.
struct JobsResponse: Codable {
    let jobs: [Job]
}
