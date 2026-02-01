import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss

    @State private var selectedProvider = "auto"
    @State private var requireApproval = true
    @State private var maxIterations = 6
    @State private var commandTimeout = 300

    var body: some View {
        NavigationView {
            Form {
                Section("AI Provider") {
                    Picker("Routing Mode", selection: $selectedProvider) {
                        Text("Automatic").tag("auto")
                        Text("OpenAI").tag("openai")
                        Text("Gemini").tag("gemini")
                        Text("Claude").tag("claude")
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Available Providers")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)

                        HStack(spacing: 12) {
                            ProviderStatusBadge(
                                name: "OpenAI",
                                isConfigured: !AppConfig.shared.openaiApiKey.isEmpty
                            )

                            ProviderStatusBadge(
                                name: "Gemini",
                                isConfigured: !AppConfig.shared.geminiApiKey.isEmpty
                            )

                            ProviderStatusBadge(
                                name: "Claude",
                                isConfigured: !AppConfig.shared.anthropicApiKey.isEmpty
                            )
                        }
                    }
                }

                Section("Safety Settings") {
                    Toggle("Require Approval for Commands", isOn: $requireApproval)

                    Stepper("Max Iterations: \(maxIterations)", value: $maxIterations, in: 1...20)

                    HStack {
                        Text("Command Timeout (seconds)")
                        Spacer()
                        TextField("300", value: $commandTimeout, format: .number)
                            .frame(width: 80)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("App Name")
                        Spacer()
                        Text("LocalAgentStudio")
                            .foregroundColor(.secondary)
                    }
                }

                Section("Help") {
                    Link(
                        destination: URL(string: "https://github.com/anthropics/claude-code")!
                    ) {
                        Label("Documentation", systemImage: "book")
                    }

                    Link(
                        destination: URL(string: "https://github.com/anthropics/claude-code/issues")!
                    ) {
                        Label("Report Issue", systemImage: "exclamationmark.circle")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ProviderStatusBadge: View {
    let name: String
    let isConfigured: Bool

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(isConfigured ? Color.green : Color.gray)
                .frame(width: 6, height: 6)

            Text(name)
                .font(.caption)

            Spacer()
        }
        .padding(8)
        .background(Color(.controlBackgroundColor))
        .cornerRadius(6)
    }
}

#Preview {
    SettingsView()
}
