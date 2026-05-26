import SwiftUI

struct ExtensionRowView: View {
    let association: FileAssociation

    var body: some View {
        HStack(spacing: 10) {
            Text(".\(association.ext)")
                .font(.system(.body, design: .monospaced).weight(.semibold))
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(minWidth: 56, idealWidth: 120, maxWidth: 150, alignment: .leading)
                .layoutPriority(1)

            Spacer(minLength: 8)

            appText
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .trailing)
                .layoutPriority(0)

            appIcon
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
        .accessibilityLabel(".\(association.ext)，当前默认打开方式 \(association.currentApp?.name ?? "未设置")")
    }

    @ViewBuilder
    private var appText: some View {
        if let app = association.currentApp {
            VStack(alignment: .trailing, spacing: 2) {
                Text(app.name)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .multilineTextAlignment(.trailing)

                Text(app.bundleIdentifier)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .multilineTextAlignment(.trailing)
            }
        } else {
            VStack(alignment: .trailing, spacing: 2) {
                Text("未设置")
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)

                Text("点击可选择可用 App")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    @ViewBuilder
    private var appIcon: some View {
        if let app = association.currentApp {
            Image(nsImage: getIcon(for: app))
                .resizable()
        } else {
            Image(systemName: "questionmark.app")
                .font(.system(size: 24))
                .foregroundStyle(.secondary)
        }
    }
}
