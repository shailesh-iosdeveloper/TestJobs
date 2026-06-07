//
//  LoadingView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

// MARK: - ViewModifier

/// Overlays a full-screen loading indicator on top of any view.
struct LoadingViewModifier: ViewModifier {

    let isLoading: Bool
    var message: String = Strings.Loading.defaultMessage

    func body(content: Content) -> some View {
        ZStack {
            content
                .disabled(isLoading)

            if isLoading {
                Color(.systemBackground)
                    .ignoresSafeArea()
                    .transition(.opacity)

                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.4)
                        .tint(.accentColor)
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: isLoading)
    }
}

// MARK: - View Extension

extension View {
    /// Overlays a full-screen loading indicator when `isLoading` is `true`.
    ///
    /// Usage:
    /// ```swift
    /// MyView()
    ///     .loading(viewModel.isLoading, message: "Loading Jobs…")
    /// ```
    func loading(_ isLoading: Bool, message: String = "Loading…") -> some View {
        modifier(LoadingViewModifier(isLoading: isLoading, message: message))
    }
}

// MARK: - Previews

#Preview("Loading active") {
    Text("Content underneath")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .loading(true, message: "Loading Jobs…")
}

#Preview("Loading inactive") {
    Text("Content visible")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .loading(false)
}
