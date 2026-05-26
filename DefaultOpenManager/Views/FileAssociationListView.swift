import SwiftUI

struct FileAssociationListView: View {
    let associations: [FileAssociation]
    let emptyTitle: String
    let emptyDescription: String
    let assignedSectionTitle: String
    let unassignedSectionTitle: String
    let showsUnassignedByDefault: Bool
    let showsEmptyState: Bool
    let onSelect: (FileAssociation) -> Void

    @State private var showsUnassignedExtensions: Bool

    init(
        associations: [FileAssociation],
        emptyTitle: String = "没有可显示的文件后缀",
        emptyDescription: String = "请刷新或调整搜索条件后再试。",
        assignedSectionTitle: String = "已有默认打开方式",
        unassignedSectionTitle: String = "没有打开方式的文件后缀",
        showsUnassignedByDefault: Bool = false,
        showsEmptyState: Bool = true,
        onSelect: @escaping (FileAssociation) -> Void
    ) {
        self.associations = associations
        self.emptyTitle = emptyTitle
        self.emptyDescription = emptyDescription
        self.assignedSectionTitle = assignedSectionTitle
        self.unassignedSectionTitle = unassignedSectionTitle
        self.showsUnassignedByDefault = showsUnassignedByDefault
        self.showsEmptyState = showsEmptyState
        self.onSelect = onSelect
        _showsUnassignedExtensions = State(initialValue: showsUnassignedByDefault)
    }

    private var assignedAssociations: [FileAssociation] {
        associations.filter { $0.currentApp != nil }
    }

    private var unassignedAssociations: [FileAssociation] {
        associations.filter { $0.currentApp == nil }
    }

    var body: some View {
        if associations.isEmpty, showsEmptyState {
            EmptyAssociationsView(
                title: emptyTitle,
                description: emptyDescription
            )
        } else {
            List {
                Section {
                    if assignedAssociations.isEmpty {
                        Text("没有已有默认打开方式的文件后缀")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.vertical, 8)
                    } else {
                        ForEach(assignedAssociations) { association in
                            associationRow(association)
                        }
                    }
                } header: {
                    Text("\(assignedSectionTitle)（\(assignedAssociations.count)）")
                        .lineLimit(1)
                        .truncationMode(.tail)
                }

                if !unassignedAssociations.isEmpty {
                    Section {
                        DisclosureGroup(
                            isExpanded: $showsUnassignedExtensions,
                            content: {
                                ForEach(unassignedAssociations) { association in
                                    associationRow(association)
                                }
                            },
                            label: {
                                HStack(spacing: 8) {
                                    Text(unassignedSectionTitle)
                                        .lineLimit(1)
                                        .truncationMode(.tail)

                                    Spacer(minLength: 8)

                                    Text("\(unassignedAssociations.count)")
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        )
                    }
                }
            }
            .listStyle(.inset)
            .onChange(of: showsUnassignedByDefault) { newValue in
                showsUnassignedExtensions = newValue
            }
        }
    }

    private func associationRow(_ association: FileAssociation) -> some View {
        ExtensionRowView(association: association)
            .contentShape(Rectangle())
            .onTapGesture {
                onSelect(association)
            }
            .padding(.vertical, 4)
    }
}

private struct EmptyAssociationsView: View {
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.badge.questionmark")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)
                .lineLimit(2)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)

            Text(description)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
