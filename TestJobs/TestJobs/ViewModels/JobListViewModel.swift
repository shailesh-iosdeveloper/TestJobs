//
//  JobListViewModel.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Foundation
import Combine

/// ViewModel for the job list screen.
///
/// Search is performed by the service layer (API-side), not filtered locally.
/// A 300 ms Combine `.debounce` on `searchText` prevents a new request on every keystroke.
@Observable
final class JobListViewModel {

    // MARK: - Observable State

    /// The jobs currently displayed in the list (result of either fetchJobs or searchJobs).
    private(set) var displayedJobs: [Job] = []

    /// The current loading / display state of the screen.
    private(set) var viewState: ViewState = .idle

    /// The user's current search query.
    /// Each change is forwarded to `searchSubject`, which drives the Combine debounce pipeline.
    var searchText: String = "" {
        didSet {
            guard searchText != oldValue else { return }
            searchSubject.send(searchText)
        }
    }

    /// `true` when the user has typed a non-empty search query.
    var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Dependencies

    private let service: JobServiceProtocol

    // MARK: - Combine

    /// Emits every new value of `searchText` into the debounce pipeline.
    /// `@ObservationIgnored` prevents `@Observable` from tracking this subject,
    /// since it is internal infrastructure, not displayable state.
    @ObservationIgnored
    private let searchSubject = PassthroughSubject<String, Never>()

    /// Retains active subscriptions for the lifetime of this ViewModel.
    @ObservationIgnored
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(service: JobServiceProtocol) {
        self.service = service
        setupSearchPipeline()
    }

    // MARK: - Combine Setup

    private func setupSearchPipeline() {
        searchSubject
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self else { return }
                Task {
                    let trimmed = query.trimmingCharacters(in: .whitespaces)
                    if trimmed.isEmpty {
                        await self.performFetch()
                    } else {
                        await self.performSearch(query: trimmed)
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    /// Loads all jobs on initial screen appearance.
    func loadJobs() async {
        await performFetch()
    }

    /// Re-runs the current query (or full fetch if search is empty). Called on pull-to-refresh / retry.
    /// Bypasses the debounce so the result is immediate.
    func refresh() async {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if query.isEmpty {
            await performFetch()
        } else {
            await performSearch(query: query)
        }
    }

    // MARK: - Testing Support

    /// Directly executes a search without the debounce delay.
    /// Intended for unit tests only — production code should set `searchText` instead.
    func performSearchDirectly(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            await performFetch()
        } else {
            await performSearch(query: trimmed)
        }
    }

    // MARK: - Private Helpers

    private func performFetch() async {
        viewState = .loading
        do {
            let jobs = try await service.fetchJobs()
            displayedJobs = jobs
            viewState = jobs.isEmpty ? .empty : .loaded
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    private func performSearch(query: String) async {
        viewState = .loading
        do {
            let jobs = try await service.searchJobs(query: query)
            displayedJobs = jobs
            viewState = jobs.isEmpty ? .empty : .loaded
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }
}
