//
//  EmptyStateView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

/// Generic empty-state placeholder with an optional refresh/clear action button.
struct EmptyStateView: View {

    let title: String
    let message: String
    var systemImageName: String = Symbols.briefcase
    /// When provided, a button with the given label will be shown.
    var actionTitle: String = Strings.EmptyState.defaultActionTitle
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: systemImageName)
                .font(.system(size: 60, weight: .light))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse.byLayer, options: .repeating)

            VStack(spacing: 8) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            if let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview("No Jobs") {
    EmptyStateView(
        title: "No Jobs Available",
        message: "There are no open positions at this time. Check back later!",
        action: {}
    )
}

#Preview("No Search Results") {
    EmptyStateView(
        title: "No Results",
        message: "No jobs match your search.",
        systemImageName: "magnifyingglass",
        action: nil
    )
}
