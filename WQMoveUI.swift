import SwiftUI
import UIKit

/// Bridge between the SwiftUI home screen and the Objective-C core in
/// main.m. The core owns all state and flow logic (source/target picking,
/// folder selection, local move, LAN transfer, update check); this model
/// only carries display strings and tap callbacks.
@objc(WQMVHomeModel) final class WQMVHomeModel: NSObject, ObservableObject {
    @objc var sourceDetail: String = "请选择" { didSet { objectWillChange.send() } }
    @objc var targetDetail: String = "请选择" { didSet { objectWillChange.send() } }
    @objc var sourceIsOfficial: Bool = false { didSet { objectWillChange.send() } }
    @objc var targetIsOfficial: Bool = false { didSet { objectWillChange.send() } }
    @objc var canMove: Bool = false { didSet { objectWillChange.send() } }
    @objc var versionText: String = "" { didSet { objectWillChange.send() } }

    @objc var onSelectSource: (() -> Void)?
    @objc var onSelectTarget: (() -> Void)?
    @objc var onStartMove: (() -> Void)?
    @objc var onCheckUpdate: (() -> Void)?
    @objc var onOpenGitHub: (() -> Void)?
    @objc var onOpenTelegram: (() -> Void)?

    @objc static func makeHomeViewController(model: WQMVHomeModel) -> UIViewController {
        UIHostingController(rootView: WQMVHomeView(model: model))
    }
}

private struct WQMVHomeView: View {
    @ObservedObject var model: WQMVHomeModel

    private var weChatGreen: Color { Color(red: 0.03, green: 0.76, blue: 0.35) }

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(weChatGreen)
                        .accessibilityHidden(true)
                    Text("微信聊天记录迁移")
                        .font(.title2.weight(.semibold))
                    Text("在微信之间移动聊天记录文件夹，或通过局域网传到另一台手机。同名文件夹会先备份，永不覆盖。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .listRowBackground(Color.clear)
            }

            Section {
                selectionRow(
                    title: "需要迁移的微信",
                    detail: model.sourceDetail,
                    systemImage: "bubble.left.and.bubble.right.fill",
                    isOfficial: model.sourceIsOfficial
                ) { model.onSelectSource?() }

                selectionRow(
                    title: "移动到",
                    detail: model.targetDetail,
                    systemImage: "tray.and.arrow.down.fill",
                    isOfficial: model.targetIsOfficial
                ) { model.onSelectTarget?() }
            } header: {
                Text("迁移")
            } footer: {
                Text("移动或传输前，请把微信从后台划掉，否则可能不完整。")
            }

            Section {
                Button {
                    model.onStartMove?()
                } label: {
                    Text("开始移动")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(weChatGreen)
                .disabled(!model.canMove)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section {
                Button { model.onCheckUpdate?() } label: {
                    Label("检查更新", systemImage: "arrow.triangle.2.circlepath")
                }
                Button { model.onOpenGitHub?() } label: {
                    Label("GitHub 项目地址", systemImage: "chevron.left.forwardslash.chevron.right")
                }
                Button { model.onOpenTelegram?() } label: {
                    Label("Telegram", systemImage: "paperplane")
                }
            } footer: {
                Text("仅支持 iOS 26.0–26.7.2 / 27.x\(model.versionText.isEmpty ? "" : " · \(model.versionText)")")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("微信迁移")
    }

    private func selectionRow(
        title: String,
        detail: String,
        systemImage: String,
        isOfficial: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(weChatGreen)
                    .frame(width: 30)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        if isOfficial {
                            Text("官方")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(weChatGreen, in: Capsule())
                        }
                    }
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title)，\(detail)")
    }
}
