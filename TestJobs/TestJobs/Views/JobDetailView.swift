//
//  JobDetailView.swift
//  TestJobs
//
//  Created by Shailesh Dharamshibhai Thakkar on 07/06/26.
//

import SwiftUI

struct JobDetailView: View {

    @State var viewModel: JobDetailViewModel

    // MARK: - Body

    var body: some View {
        Group {
            switch viewModel.viewState {
            case .error(let message):
                ErrorView(message: message) {
                    Task { await viewModel.refreshJob() }
                }
            default:
                scrollContent
            }
        }
        .navigationTitle(viewModel.job.company)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await viewModel.refreshJob() }
        .loading(viewModel.viewState == .loading)
    }

    // MARK: - Scrollable Content

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headerSection
                Divider().padding(.horizontal)
                infoGrid
                Divider().padding(.horizontal)
                descriptionSection
                requirementsSection
                benefitsSection
                companySection
            }
            .padding(.bottom, 32)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.job.title)
                .font(.title2)
                .fontWeight(.bold)
                .fixedSize(horizontal: false, vertical: true)

            Text(viewModel.job.company)
                .font(.title3)
                .foregroundStyle(.secondary)

            HStack {
                Label(viewModel.locationDisplay, systemImage: Symbols.mappinAndEllipse)
                    .lineLimit(1)
                Spacer()
                Label(viewModel.timeAgoPosted, systemImage: Symbols.calendar)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding()
    }

    // MARK: - Info Grid

    private var infoGrid: some View {
        HStack(spacing: 0) {
            infoCell(
                icon: Symbols.dollarsignCircleFill,
                value: viewModel.formattedSalary,
                label: Strings.JobDetail.salaryLabel
            )
            Divider()
            infoCell(
                icon: Symbols.briefcaseFill,
                value: viewModel.employmentTypeDisplay,
                label: Strings.JobDetail.typeLabel
            )
            Divider()
            infoCell(
                icon: viewModel.job.remote ? Symbols.houseFill : Symbols.buildingFill,
                value: viewModel.job.remote ? Strings.JobDetail.remoteValue : Strings.JobDetail.onSiteValue,
                label: Strings.JobDetail.locationLabel
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    private func infoCell(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.tint)
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Description

    private var descriptionSection: some View {
        sectionBlock(title: Strings.JobDetail.aboutRoleTitle) {
            Text(viewModel.job.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Requirements

    private var requirementsSection: some View {
        sectionBlock(title: Strings.JobDetail.requirementsTitle) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(viewModel.job.requirements, id: \.self) { requirement in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: Symbols.checkmarkCircleFill)
                            .foregroundStyle(.green)
                            .font(.subheadline)
                            .padding(.top, 1)
                        Text(requirement)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    // MARK: - Benefits

    private var benefitsSection: some View {
        sectionBlock(title: Strings.JobDetail.benefitsTitle) {
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 10
            ) {
                ForEach(viewModel.job.benefits, id: \.self) { benefit in
                    HStack(spacing: 6) {
                        Image(systemName: Symbols.starFill)
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                        Text(benefit)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    // MARK: - Company

    private var companySection: some View {
        sectionBlock(title: Strings.JobDetail.aboutCompany(viewModel.job.company)) {
            Text(viewModel.job.companyDescription)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Helper

    private func sectionBlock<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            content()
        }
        .padding()
    }
}

// MARK: - Previews

#Preview {
    NavigationStack {
        JobDetailView(viewModel: JobDetailViewModel(job: .preview))
    }
}

#Preview("Remote Job") {
    NavigationStack {
        JobDetailView(viewModel: JobDetailViewModel(job: .previewRemote))
    }
}

