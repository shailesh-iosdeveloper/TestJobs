//
//  ContentView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

/// Root content view — thin wrapper so `TestJobsApp` retains a stable root view type.
/// All real logic lives in `JobListView` and the MVVM layer beneath it.
struct ContentView: View {
    var service: JobServiceProtocol = JobService()

    var body: some View {
        JobListView(service: service)
    }
}

#Preview {
    ContentView()
}
