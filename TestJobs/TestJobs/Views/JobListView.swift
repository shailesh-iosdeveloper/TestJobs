//
//  JobListView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

struct JobListView: View {

    @State private var viewModel: JobListViewModel

    // MARK: - Init

    /// Designated initialiser that accepts a service for dependency injection.
    /// The default argument uses the production `JobService` so call sites don't
    /// need to supply a value unless they want to inject a mock.
    init(service: JobServiceProtocol = JobService()) {
        _viewModel = State(wrappedValue: JobListViewModel(service: service))
    }

    // MARK: - Body

    var body: some View {
        @Bindable var vm = viewModel

        NavigationStack {
            Group {
                switch viewModel.viewState {
                case .idle, .loading:
                    Color.clear

                case .loaded:
                    jobListContent
                        .transition(.opacity)

                case .empty:
                    EmptyStateView(
                        title: viewModel.isSearching ? Strings.EmptyState.noResultsTitle : Strings.EmptyState.noJobsTitle,
                        message: viewModel.isSearching
                            ? Strings.EmptyState.noResultsMessage(query: viewModel.searchText)
                            : Strings.EmptyState.noJobsMessage,
                        systemImageName: viewModel.isSearching ? Symbols.magnifyingGlass : Symbols.briefcase,
                        action: viewModel.isSearching ? nil : { Task { await viewModel.refresh() } }
                    )
                    .transition(.opacity)

                case .error(let message):
                    ErrorView(message: message) {
                        Task { await viewModel.refresh() }
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: viewModel.viewState)
            .navigationTitle(Strings.JobList.navigationTitle)
            .toolbar { toolbarContent }
            .searchable(
                text: $vm.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Strings.JobList.searchPrompt
            )
            .task { await viewModel.loadJobs() }
            .refreshable { await viewModel.refresh() }
        }
        .loading(
            viewModel.viewState == .idle || viewModel.viewState == .loading,
            message: Strings.Loading.loadingJobs
        )
    }

    // MARK: - Sub-views

    @ViewBuilder
    private var jobListContent: some View {
        List(viewModel.displayedJobs) { job in
            NavigationLink(value: job) {
                JobRowView(job: job)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
        .listStyle(.plain)
        .navigationDestination(for: Job.self) { job in
            JobDetailView(
                viewModel: JobDetailViewModel(job: job, service: JobService())
            )
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Text(Strings.JobList.jobCount(viewModel.displayedJobs.count))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview

#Preview("Live Data") {
    JobListView()
}

#Preview("Loading") {
    JobListView(service: SlowMockJobService())
}

// MARK: - Preview Helpers

private final class SlowMockJobService: JobServiceProtocol {
    func fetchJobs() async throws -> [Job] {
        try await Task.sleep(for: .seconds(9_999))
        return []
    }

    func searchJobs(query: String) async throws -> [Job] {
        try await Task.sleep(for: .seconds(9_999))
        return []
    }

    func fetchJob(id: String) async throws -> Job {
        throw JobServiceError.jobNotFound(id: id)
    }
}
