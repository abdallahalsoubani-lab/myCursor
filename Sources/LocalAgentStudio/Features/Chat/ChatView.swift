import SwiftUI

struct MainChatView: View {
    let project: Project
    let onChangeProject: () -> Void

    @StateObject private var viewModel: ChatViewModel
    @State private var showSettings = false

    init(project: Project, onChangeProject: @escaping () -> Void) {
        self.project = project
        self.onChangeProject = onChangeProject
        _viewModel = StateObject(wrappedValue: ChatViewModel(project: project))
    }

    var body: some View {
        NavigationSplitView {
            SidebarView(project: project, onChangeProject: onChangeProject)
        } detail: {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(project.type.icon)
                                .font(.title3)
                            Text(project.name)
                                .font(.headline)
                        }
                        Text(project.path)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button(action: onChangeProject) {
                        Label("Change Project", systemImage: "folder")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)

                    Button(action: { showSettings = true }) {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .border(Color(.separator), width: 1)

                // Messages
                ChatMessagesView(messages: viewModel.messages)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Input
                ChatInputView(
                    inputText: $viewModel.inputText,
                    isLoading: viewModel.isLoading,
                    onSend: {
                        Task {
                            await viewModel.sendMessage()
                        }
                    }
                )
                .padding()
                .background(Color(.controlBackgroundColor))
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
}

struct ChatMessagesView: View {
    let messages: [Message]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                }
                .padding()
                .onChange(of: messages.count) { _ in
                    if let lastMessage = messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

struct MessageBubble: View {
    let message: Message

    var body: some View {
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
            HStack {
                if message.role == .user {
                    Spacer()
                }

                VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 8) {
                    Text(message.content)
                        .textSelection(.enabled)
                        .padding(12)
                        .background(message.role == .user ? Color.blue : Color(.controlBackgroundColor))
                        .foregroundColor(message.role == .user ? .white : .primary)
                        .cornerRadius(12)

                    if let metadata = message.metadata {
                        MetadataView(metadata: metadata)
                    }
                }

                if message.role == .assistant {
                    Spacer()
                }
            }

            Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

struct MetadataView: View {
    let metadata: MessageMetadata

    @State private var expandedSection: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let plan = metadata.plan {
                DisclosureGroup("📋 Plan (\(plan.steps.count) steps)", isExpanded: Binding(
                    get: { expandedSection == "plan" },
                    set: { expandedSection = $0 ? "plan" : nil }
                )) {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(plan.steps, id: \.index) { step in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(step.index).")
                                    .font(.caption.bold())
                                    .foregroundColor(.blue)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.description)
                                        .font(.caption)
                                        .fontWeight(.semibold)

                                    Text(step.details)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .padding(8)
                }
                .font(.caption)
                .padding(8)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(6)
            }

            if !metadata.changes.isEmpty {
                DisclosureGroup("📝 Changes (\(metadata.changes.count) files)", isExpanded: Binding(
                    get: { expandedSection == "changes" },
                    set: { expandedSection = $0 ? "changes" : nil }
                )) {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(metadata.changes, id: \.filePath) { change in
                            HStack(spacing: 8) {
                                Image(systemName: operationIcon(change.operation))
                                    .foregroundColor(operationColor(change.operation))
                                    .font(.caption)

                                Text(change.filePath)
                                    .font(.caption2)
                                    .lineLimit(1)

                                Spacer()

                                Text("\(change.lineCount) lines")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(8)
                }
                .font(.caption)
                .padding(8)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(6)
            }
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }

    private func operationIcon(_ operation: String) -> String {
        switch operation {
        case "create":
            return "plus"
        case "delete":
            return "minus"
        default:
            return "pencil"
        }
    }

    private func operationColor(_ operation: String) -> Color {
        switch operation {
        case "create":
            return .green
        case "delete":
            return .red
        default:
            return .orange
        }
    }
}

struct ChatInputView: View {
    @Binding var inputText: String
    let isLoading: Bool
    let onSend: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            TextField("Describe your task...", text: $inputText)
                .textFieldStyle(.roundedBorder)
                .disabled(isLoading)

            Button(action: onSend) {
                if isLoading {
                    ProgressView()
                        .frame(width: 16, height: 16)
                } else {
                    Image(systemName: "paperplane.fill")
                }
            }
            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
        }
    }
}

struct SidebarView: View {
    let project: Project
    let onChangeProject: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            List {
                Section("Project") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text(project.type.icon)
                                .font(.title3)
                            Text(project.name)
                                .fontWeight(.semibold)
                        }

                        Text(project.path)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 8)
                }

                if !project.frameworks.isEmpty {
                    Section("Frameworks") {
                        ForEach(project.frameworks, id: \.self) { framework in
                            Text(framework)
                                .font(.caption)
                        }
                    }
                }

                if !project.buildCommands.isEmpty {
                    Section("Build Commands") {
                        ForEach(project.buildCommands, id: \.self) { command in
                            Text(command)
                                .font(.caption)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .listStyle(.sidebar)

            Divider()

            VStack(spacing: 8) {
                Button(action: onChangeProject) {
                    Label("Change Project", systemImage: "folder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding(8)
            }
            .padding(8)
        }
    }
}

#Preview {
    let project = Project(
        name: "My App",
        path: "/Users/test/MyApp",
        type: .xcodeIOS,
        frameworks: ["SwiftUI", "Combine"]
    )

    MainChatView(project: project, onChangeProject: {})
}
