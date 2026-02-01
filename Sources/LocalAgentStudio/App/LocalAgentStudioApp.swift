import SwiftUI

@main
struct LocalAgentStudioApp: App {
    @StateObject private var appState = AppState()
    @State private var selectedProject: Project?

    var body: some Scene {
        WindowGroup {
            ZStack {
                if !AIRouter.shared.isAnyProviderConfigured() {
                    ConfigurationWarningView()
                } else if selectedProject == nil {
                    ProjectPickerView(selectedProject: $selectedProject)
                } else if let project = selectedProject {
                    MainChatView(project: project, onChangeProject: {
                        selectedProject = nil
                    })
                }
            }
        }
    }
}

class AppState: ObservableObject {
    @Published var currentProject: Project?
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var error: String?
}

struct ConfigurationWarningView: View {
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.orange)

                Text("API Keys Not Configured")
                    .font(.headline)

                Text("Please configure at least one AI provider (OpenAI, Gemini, or Claude) by creating a .env file in the app bundle or ~/Library/Application Support/LocalAgentStudio/")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()

            VStack(spacing: 12) {
                Text("Setup Instructions:")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Text("1")
                            .font(.caption.bold())
                            .frame(width: 24, height: 24)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(Circle())

                        Text("Copy .env.example to .env")
                            .font(.caption)
                    }

                    HStack(spacing: 12) {
                        Text("2")
                            .font(.caption.bold())
                            .frame(width: 24, height: 24)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(Circle())

                        Text("Add your API keys from OpenAI, Gemini, or Claude")
                            .font(.caption)
                    }

                    HStack(spacing: 12) {
                        Text("3")
                            .font(.caption.bold())
                            .frame(width: 24, height: 24)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(Circle())

                        Text("Restart the application")
                            .font(.caption)
                    }
                }
                .padding(12)
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
            }
            .padding()
            .frame(maxWidth: 400)

            Button(action: {
                if let url = URL(string: "file:///\(NSHomeDirectory())/Library/Application%20Support/LocalAgentStudio/") {
                    NSWorkspace.shared.open(url)
                }
            }) {
                Label("Open Support Folder", systemImage: "folder")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    LocalAgentStudioApp()
}
