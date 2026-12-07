import SwiftUI

struct SettingsView: View {
    @ObservedObject var controller: AppController
    @ObservedObject var settings: AppSettings
    @State private var refresh = 0

    var body: some View {
        Form {
            Section("Dictation") {
                Picker("Trigger", selection: $settings.triggerKey) {
                    Text("Double-tap either ⌘").tag(TriggerKey.either)
                    Text("Double-tap left ⌘").tag(TriggerKey.left)
                    Text("Double-tap right ⌘").tag(TriggerKey.right)
                }
                Toggle("Type words live while I speak", isOn: $settings.liveTyping)
                Text(settings.liveTyping
                     ? "Confirmed words are typed at the cursor as you talk."
                     : "Everything is pasted at once when you finish.")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("Play start/stop sounds", isOn: $settings.playSounds)
                Toggle("Launch at login", isOn: $settings.launchAtLogin)
            }

            Section("Transcription") {
                Picker("Language", selection: $settings.language) {
                    ForEach(AppSettings.languages, id: \.code) { lang in
                        Text(lang.name).tag(lang.code)
                    }
                }
                Picker("Model", selection: $settings.modelFileName) {
                    ForEach(modelChoices, id: \.self) { Text($0).tag($0) }
                }
                .disabled(controller.state != .idle)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Custom words (names, products, jargon)")
                    TextField("e.g. Sayso, Ishaq, Turborepo, Supabase", text: $settings.vocabulary, axis: .vertical)
                        .lineLimit(2...4)
                }
            }

            Section("Permissions") {
                permissionRow(
                    "Microphone",
                    granted: controller.microphoneGranted,
                    action: { controller.requestMicrophone() }
                )
                permissionRow(
                    "Accessibility (⌘⌘ shortcut and typing)",
                    granted: controller.accessibilityGranted,
                    action: { controller.promptAccessibility() }
                )
                Button("Re-check") { refresh += 1; controller.startHotkey() }
            }
            .id(refresh)

            Section {
                Text("Everything runs on this Mac. Audio never leaves your computer.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 520, height: 600)
    }

    private var modelChoices: [String] {
        var models = controller.availableModels
        if !models.contains(settings.modelFileName) { models.insert(settings.modelFileName, at: 0) }
        return models
    }

    @ViewBuilder
    private func permissionRow(_ title: String, granted: Bool, action: @escaping () -> Void) -> some View {
        HStack {
            Image(systemName: granted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(granted ? .green : .orange)
            Text(title)
            Spacer()
            if !granted { Button("Grant…", action: action) }
        }
    }
}
