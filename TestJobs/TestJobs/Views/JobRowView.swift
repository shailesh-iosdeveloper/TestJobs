//
//  JobRowView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

struct JobRowView: View {

    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // MARK: Top row — title + employment badge
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(job.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text(job.company)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                EmploymentTypeBadge(type: job.employmentType)
            }

            // MARK: Bottom row — location + salary + time
            HStack(spacing: 0) {
                Label {
                    Text(job.remote ? Strings.JobRow.remoteLabel : job.location)
                        .lineLimit(1)
                } icon: {
                    Image(systemName: Symbols.mappinCircleFill)
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Spacer()

                Text(job.salaryRange)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.tint)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Employment Type Badge

private struct EmploymentTypeBadge: View {
    let type: Job.EmploymentType

    var body: some View {
        Text(type.rawValue)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(badgeColor.opacity(0.15))
            .foregroundStyle(badgeColor)
            .clipShape(Capsule())
    }

    private var badgeColor: Color {
        switch type {
        case .fullTime:   return .blue
        case .partTime:   return .purple
        case .contract:   return .orange
        case .internship: return .green
        case .freelance:  return .pink
        }
    }
}

// MARK: - Previews

#Preview {
    List {
        JobRowView(job: .preview)
        JobRowView(job: .previewRemote)
    }
    .listStyle(.plain)
}
