//
//  ErrorView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

/// Full-screen error state with a message and a retry action.
struct ErrorView: View {

    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: Symbols.exclamationTriangle)
                .font(.system(size: 60))
                .foregroundStyle(.orange)
                .symbolEffect(.bounce, options: .nonRepeating)

            VStack(spacing: 8) {
                Text(Strings.Error.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button(Strings.Error.retryButton, action: retryAction)
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    ErrorView(
        message: "Could not locate the jobs data file. Please reinstall the app.",
        retryAction: {}
    )
}
