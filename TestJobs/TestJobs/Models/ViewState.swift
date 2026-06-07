//
//  ViewState.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

/// Represents the current loading/display state for a view.
enum ViewState: Equatable {
    /// Initial state before any data load has been requested.
    case idle
    /// Data is currently being fetched.
    case loading
    /// Data was successfully loaded and is available.
    case loaded
    /// Data loaded successfully but the result set is empty.
    case empty
    /// An error occurred during loading. The associated value contains the user-facing message.
    case error(String)
}
