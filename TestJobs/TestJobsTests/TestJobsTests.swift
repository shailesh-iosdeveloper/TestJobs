//
//  TestJobsTests.swift
//  TestJobsTests
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import Testing
import Foundation
@testable import TestJobs

// MARK: - Mock Service

/// Test double that returns configurable results without touching the file system.
@MainActor
final class MockJobService: JobServiceProtocol {

    // MARK: Configuration
    var stubbedJobs: [Job] = MockData.jobs
    var shouldThrow: Bool = false
    var errorToThrow: Error = JobServiceError.resourceNotFound
    var simulatedDelay: Duration = .zero

    // MARK: Tracking
    private(set) var fetchJobsCallCount = 0
    private(set) var searchJobsCallCount = 0
    private(set) var lastSearchQuery: String?
    private(set) var fetchJobCallCount = 0
    private(set) var lastFetchedJobID: String?

    // MARK: JobServiceProtocol
    func fetchJobs() async throws -> [Job] {
        fetchJobsCallCount += 1
        if simulatedDelay > .zero { try await Task.sleep(for: simulatedDelay) }
        if shouldThrow { throw errorToThrow }
        return stubbedJobs
    }

    func searchJobs(query: String) async throws -> [Job] {
        searchJobsCallCount += 1
        lastSearchQuery = query
        if simulatedDelay > .zero { try await Task.sleep(for: simulatedDelay) }
        if shouldThrow { throw errorToThrow }
        let lowercased = query.lowercased()
        return stubbedJobs.filter {
            $0.title.lowercased().contains(lowercased) ||
            $0.company.lowercased().contains(lowercased)
        }
    }

    func fetchJob(id: String) async throws -> Job {
        fetchJobCallCount += 1
        lastFetchedJobID = id
        if shouldThrow { throw errorToThrow }
        guard let job = stubbedJobs.first(where: { $0.id == id }) else {
            throw JobServiceError.jobNotFound(id: id)
        }
        return job
    }
}

// MARK: - Mock Data

enum MockData {
    static let jobs: [Job] = [
        Job(id: "T001", title: "iOS Engineer", company: "Apple",
            companyDescription: "Apple Inc.", location: "Cupertino, CA",
            remote: false, employmentType: .fullTime,
            salaryMin: 150_000, salaryMax: 200_000, currency: "$",
            description: "Build iOS apps.", requirements: ["Swift", "SwiftUI"],
            benefits: ["Health", "401k"], postedDate: "2026-06-01T00:00:00Z"),
        Job(id: "T002", title: "Android Developer", company: "Google",
            companyDescription: "Google LLC", location: "Mountain View, CA",
            remote: true, employmentType: .fullTime,
            salaryMin: 140_000, salaryMax: 190_000, currency: "$",
            description: "Build Android apps.", requirements: ["Kotlin"],
            benefits: ["Health", "Meals"], postedDate: "2026-05-28T00:00:00Z"),
        Job(id: "T003", title: "React Native Dev", company: "Shopify",
            companyDescription: "Shopify Inc.", location: "Ottawa, Canada",
            remote: true, employmentType: .contract,
            salaryMin: 100_000, salaryMax: 140_000, currency: "$",
            description: "Build cross-platform features.", requirements: ["RN", "TypeScript"],
            benefits: ["Remote", "RSU"], postedDate: "2026-06-05T00:00:00Z")
    ]
}

// ============================================================
// MARK: - JobListViewModel Tests
// ============================================================

@Suite("JobListViewModel")
@MainActor
struct JobListViewModelTests {

    // MARK: Initial State

    @Test("Initial state is idle with empty displayedJobs")
    func testInitialState() {
        let sut = JobListViewModel(service: MockJobService())
        #expect(sut.viewState == .idle)
        #expect(sut.displayedJobs.isEmpty)
        #expect(sut.searchText.isEmpty)
        #expect(!sut.isSearching)
    }

    // MARK: loadJobs

    @Test("loadJobs populates displayedJobs and sets state to loaded")
    func testLoadJobsSuccess() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        #expect(sut.viewState == .loaded)
        #expect(sut.displayedJobs.count == MockData.jobs.count)
        #expect(service.fetchJobsCallCount == 1)
    }

    @Test("loadJobs with empty result sets state to empty")
    func testLoadJobsEmpty() async {
        let service = MockJobService()
        service.stubbedJobs = []
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        #expect(sut.viewState == .empty)
        #expect(sut.displayedJobs.isEmpty)
    }

    @Test("loadJobs with service error sets error state")
    func testLoadJobsError() async {
        let service = MockJobService()
        service.shouldThrow = true
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        if case .error(let message) = sut.viewState {
            #expect(!message.isEmpty)
        } else {
            Issue.record("Expected .error state but got \(sut.viewState)")
        }
    }

    // MARK: refresh

    @Test("refresh with empty searchText calls fetchJobs")
    func testRefreshWithEmptySearchCallsFetch() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        await sut.refresh()
        #expect(service.fetchJobsCallCount == 2)
        #expect(service.searchJobsCallCount == 0)
    }

    @Test("refresh with active search query calls searchJobs not fetchJobs")
    func testRefreshWithQueryCallsSearch() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        // Bypass debounce by calling refresh directly after setting searchText
        sut.searchText = "ios"
        await sut.refresh()
        #expect(service.searchJobsCallCount == 1)
        #expect(service.lastSearchQuery == "ios")
        // fetchJobs was only called for the initial loadJobs
        #expect(service.fetchJobsCallCount == 1)
    }

    // MARK: API-driven Search

    @Test("searchJobs is called with the trimmed query")
    func testSearchCallsServiceWithTrimmedQuery() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()
        await sut.performSearchDirectly(query: "  ios  ")
        #expect(service.searchJobsCallCount == 1)
        #expect(service.lastSearchQuery == "ios")
    }

    @Test("search returns matching jobs from service")
    func testSearchReturnsMatchingJobs() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.performSearchDirectly(query: "ios")
        #expect(sut.viewState == .loaded)
        #expect(sut.displayedJobs.count == 1)
        #expect(sut.displayedJobs.first?.id == "T001")
    }

    @Test("search by company name returns matching jobs")
    func testSearchByCompany() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.performSearchDirectly(query: "google")
        #expect(sut.displayedJobs.count == 1)
        #expect(sut.displayedJobs.first?.company == "Google")
    }

    @Test("search with no matches sets state to empty")
    func testSearchNoMatchSetsEmpty() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.performSearchDirectly(query: "zyxwvutsr")
        #expect(sut.viewState == .empty)
        #expect(sut.displayedJobs.isEmpty)
    }

    @Test("search returns multiple matches for shared keyword")
    func testSearchMultipleMatches() async {
        let service = MockJobService()
        service.stubbedJobs = MockData.jobs + [
            Job(id: "T004", title: "Senior iOS Architect", company: "Meta",
                companyDescription: "Meta Platforms", location: "Menlo Park, CA",
                remote: false, employmentType: .fullTime,
                salaryMin: 180_000, salaryMax: 250_000, currency: "$",
                description: "Lead iOS arch.", requirements: ["Swift"],
                benefits: ["Health"], postedDate: "2026-06-07T00:00:00Z")
        ]
        let sut = JobListViewModel(service: service)
        await sut.performSearchDirectly(query: "iOS")
        #expect(sut.displayedJobs.count == 2)
    }

    @Test("search error sets error state")
    func testSearchError() async {
        let service = MockJobService()
        service.shouldThrow = true
        let sut = JobListViewModel(service: service)
        await sut.performSearchDirectly(query: "ios")
        if case .error(let msg) = sut.viewState {
            #expect(!msg.isEmpty)
        } else {
            Issue.record("Expected .error state but got \(sut.viewState)")
        }
    }

    // MARK: Debounce

    @Test("rapid searchText changes result in only one searchJobs call")
    func testDebounceCoalescesRapidChanges() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()

        // Simulate rapid keystrokes — all within the 300 ms Combine debounce window.
        sut.searchText = "i"
        sut.searchText = "io"
        sut.searchText = "ios"

        // Wait beyond the 300 ms window so Combine's DispatchQueue.main scheduler fires,
        // then yield to the main queue once more to let the async Task it spawns complete.
        try? await Task.sleep(for: .milliseconds(400))
        await MainActor.run {}

        // Only the final value "ios" should have triggered a search call.
        #expect(service.searchJobsCallCount == 1)
        #expect(service.lastSearchQuery == "ios")
    }

    @Test("clearing searchText after search triggers fetchJobs")
    func testClearingSearchTriggersFetch() async {
        let service = MockJobService()
        let sut = JobListViewModel(service: service)
        await sut.loadJobs()

        sut.searchText = "ios"
        try? await Task.sleep(for: .milliseconds(400))
        await MainActor.run {}

        sut.searchText = ""
        try? await Task.sleep(for: .milliseconds(400))
        await MainActor.run {}

        // First fetchJobs from loadJobs, second from clearing search.
        #expect(service.fetchJobsCallCount == 2)
    }

    // MARK: isSearching

    @Test("isSearching is false when searchText is empty")
    func testIsSearchingFalse() {
        let sut = JobListViewModel(service: MockJobService())
        sut.searchText = ""
        #expect(!sut.isSearching)
    }

    @Test("isSearching is false when searchText is whitespace only")
    func testIsSearchingWhitespace() {
        let sut = JobListViewModel(service: MockJobService())
        sut.searchText = "   "
        #expect(!sut.isSearching)
    }

    @Test("isSearching is true when searchText contains non-whitespace")
    func testIsSearchingTrue() {
        let sut = JobListViewModel(service: MockJobService())
        sut.searchText = "Swift"
        #expect(sut.isSearching)
    }
}

// ============================================================
// MARK: - JobDetailViewModel Tests
// ============================================================

@Suite("JobDetailViewModel")
@MainActor
struct JobDetailViewModelTests {

    @Test("Initial state is loaded with provided job")
    func testInitialState() {
        let job = MockData.jobs[0]
        let sut = JobDetailViewModel(job: job)
        #expect(sut.viewState == .loaded)
        #expect(sut.job == job)
    }

    @Test("formattedSalary returns job salaryRange")
    func testFormattedSalary() {
        let job = MockData.jobs[0]
        let sut = JobDetailViewModel(job: job)
        #expect(sut.formattedSalary == job.salaryRange)
    }

    @Test("formattedPostedDate returns job formattedPostedDate")
    func testFormattedPostedDate() {
        let job = MockData.jobs[0]
        let sut = JobDetailViewModel(job: job)
        #expect(sut.formattedPostedDate == job.formattedPostedDate)
    }

    @Test("locationDisplay contains Remote for remote jobs")
    func testLocationDisplayRemote() {
        let remoteJob = MockData.jobs[1] // remote: true
        let sut = JobDetailViewModel(job: remoteJob)
        #expect(sut.locationDisplay.contains("Remote"))
        #expect(sut.locationDisplay.contains(remoteJob.location))
    }

    @Test("locationDisplay returns plain location for on-site jobs")
    func testLocationDisplayOnSite() {
        let onSiteJob = MockData.jobs[0] // remote: false
        let sut = JobDetailViewModel(job: onSiteJob)
        #expect(sut.locationDisplay == onSiteJob.location)
        #expect(!sut.locationDisplay.contains("Remote"))
    }

    @Test("employmentTypeDisplay returns correct raw value")
    func testEmploymentTypeDisplay() {
        let contractJob = MockData.jobs[2] // .contract
        let sut = JobDetailViewModel(job: contractJob)
        #expect(sut.employmentTypeDisplay == "Contract")
    }

    @Test("refreshJob does nothing without injected service")
    func testRefreshWithoutService() async {
        let job = MockData.jobs[0]
        let sut = JobDetailViewModel(job: job, service: nil)
        await sut.refreshJob()
        #expect(sut.viewState == .loaded)
        #expect(sut.job == job)
    }

    @Test("refreshJob updates job on success")
    func testRefreshJobSuccess() async {
        let service = MockJobService()
        let job = MockData.jobs[0]
        let sut = JobDetailViewModel(job: job, service: service)
        await sut.refreshJob()
        #expect(sut.viewState == .loaded)
        #expect(service.fetchJobCallCount == 1)
        #expect(service.lastFetchedJobID == job.id)
    }

    @Test("refreshJob sets error state on service failure")
    func testRefreshJobError() async {
        let service = MockJobService()
        service.shouldThrow = true
        let sut = JobDetailViewModel(job: MockData.jobs[0], service: service)
        await sut.refreshJob()
        if case .error(let msg) = sut.viewState {
            #expect(!msg.isEmpty)
        } else {
            Issue.record("Expected .error state but got \(sut.viewState)")
        }
    }
}

// ============================================================
// MARK: - Job Model Tests
// ============================================================

@Suite("Job Model")
@MainActor
struct JobModelTests {

    @Test("salaryRange formats numbers with currency prefix and separators")
    func testSalaryRangeFormatting() {
        let job = MockData.jobs[0]
        let range = job.salaryRange
        #expect(range.hasPrefix("$"))
        #expect(range.contains("1,₹50"))
        #expect(range.contains("2,00"))
    }

    @Test("salaryRange uses custom currency symbol")
    func testSalaryRangeCurrency() {
        let job = Job(id: "X1", title: "Dev", company: "Co",
                      companyDescription: "Desc", location: "London",
                      remote: true, employmentType: .fullTime,
                      salaryMin: 80_000, salaryMax: 120_000, currency: "£",
                      description: "Role", requirements: [], benefits: [],
                      postedDate: "2026-01-01T00:00:00Z")
        #expect(job.salaryRange.hasPrefix("£"))
    }

    @Test("formattedPostedDate returns non-empty string for valid ISO date")
    func testFormattedPostedDateValid() {
        let job = MockData.jobs[0]
        let result = job.formattedPostedDate
        #expect(!result.isEmpty)
        #expect(result.contains("2026"))
    }

    @Test("formattedPostedDate falls back to raw string for invalid date")
    func testFormattedPostedDateInvalid() {
        let job = Job(id: "X2", title: "Dev", company: "Co",
                      companyDescription: "Desc", location: "Remote",
                      remote: true, employmentType: .partTime,
                      salaryMin: 0, salaryMax: 0, currency: "$",
                      description: "Role", requirements: [], benefits: [],
                      postedDate: "not-a-date")
        #expect(job.formattedPostedDate == "not-a-date")
    }

    @Test("timeAgoPosted returns Today for today's date")
    func testTimeAgoPostedToday() {
        let iso = ISO8601DateFormatter()
        let today = iso.string(from: Date())
        let job = Job(id: "X3", title: "Dev", company: "Co",
                      companyDescription: "Desc", location: "Remote",
                      remote: true, employmentType: .freelance,
                      salaryMin: 50, salaryMax: 100, currency: "$",
                      description: "Role", requirements: [], benefits: [],
                      postedDate: today)
        #expect(job.timeAgoPosted == "Today")
    }

    @Test("timeAgoPosted returns Recently for unparseable date")
    func testTimeAgoPostedUnparseable() {
        let job = Job(id: "X4", title: "Dev", company: "Co",
                      companyDescription: "Desc", location: "Remote",
                      remote: false, employmentType: .internship,
                      salaryMin: 40, salaryMax: 50, currency: "$",
                      description: "Role", requirements: [], benefits: [],
                      postedDate: "bad-date")
        #expect(job.timeAgoPosted == "Recently")
    }

    @Test("Jobs with same id are equal")
    func testEquatableSame() {
        #expect(MockData.jobs[0] == MockData.jobs[0])
    }

    @Test("Jobs with different ids are not equal")
    func testEquatableDifferent() {
        #expect(MockData.jobs[0] != MockData.jobs[1])
    }

    @Test("Job can be used in a Set without duplicates")
    func testHashable() {
        let set = Set(MockData.jobs + MockData.jobs)
        #expect(set.count == MockData.jobs.count)
    }

    @Test("Job round-trips through JSON Codable")
    func testCodableRoundTrip() throws {
        let original = MockData.jobs[0]
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Job.self, from: data)
        #expect(decoded == original)
    }

    @Test("EmploymentType raw values match expected strings")
    func testEmploymentTypeRawValues() {
        #expect(Job.EmploymentType.fullTime.rawValue   == "Full-time")
        #expect(Job.EmploymentType.partTime.rawValue   == "Part-time")
        #expect(Job.EmploymentType.contract.rawValue   == "Contract")
        #expect(Job.EmploymentType.internship.rawValue == "Internship")
        #expect(Job.EmploymentType.freelance.rawValue  == "Freelance")
    }

    @Test("EmploymentType CaseIterable covers all 5 cases")
    func testEmploymentTypeCaseIterable() {
        #expect(Job.EmploymentType.allCases.count == 5)
    }
}

// ============================================================
// MARK: - ViewState Tests
// ============================================================

@Suite("ViewState")
struct ViewStateTests {

    @Test("Error associated value stores message correctly")
    func testErrorAssociatedValue() {
        let state = ViewState.error("Network error")
        if case .error(let msg) = state {
            #expect(msg == "Network error")
        } else {
            Issue.record("Expected .error state")
        }
    }

    @Test("Same states are equal")
    func testEquality() {
        #expect(ViewState.idle    == .idle)
        #expect(ViewState.loading == .loading)
        #expect(ViewState.loaded  == .loaded)
        #expect(ViewState.empty   == .empty)
        #expect(ViewState.error("x") == .error("x"))
    }

    @Test("Different states are not equal")
    func testInequality() {
        #expect(ViewState.idle    != .loading)
        #expect(ViewState.loaded  != .empty)
        #expect(ViewState.error("A") != .error("B"))
    }
}

// ============================================================
// MARK: - JobServiceError Tests
// ============================================================

@Suite("JobServiceError")
struct JobServiceErrorTests {

    @Test("resourceNotFound has non-empty description")
    func testResourceNotFoundDescription() {
        let error = JobServiceError.resourceNotFound
        #expect(!(error.errorDescription ?? "").isEmpty)
    }

    @Test("jobNotFound includes the missing id")
    func testJobNotFoundDescription() {
        let error = JobServiceError.jobNotFound(id: "MISSING")
        let desc = error.errorDescription ?? ""
        #expect(desc.contains("MISSING"))
    }

    @Test("decodingFailed includes underlying error description")
    func testDecodingFailedDescription() {
        struct FakeError: LocalizedError {
            var errorDescription: String? { "fake decode error" }
        }
        let error = JobServiceError.decodingFailed(underlying: FakeError())
        #expect((error.errorDescription ?? "").contains("fake decode error"))
    }
}
