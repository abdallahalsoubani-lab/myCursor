import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var inputText: String = ""
    @Published var isLoading = false
    @Published var error: String?

    private let project: Project
    private let aiRouter = AIRouter.shared
    private let fileTools = FileSystemTools.shared

    init(project: Project) {
        self.project = project
        addWelcomeMessage()
    }

    private func addWelcomeMessage() {
        let welcome = Message(
            role: .system,
            content: "Welcome! I'm your AI coding agent. I can help you:\n\n• Fix build errors\n• Add new features\n• Refactor code\n• Run tests\n• And more!\n\nWhat would you like to do?"
        )
        messages.append(welcome)
    }

    func sendMessage() async {
        let userMessage = inputText.trimmingCharacters(in: .whitespaces)
        guard !userMessage.isEmpty else { return }

        inputText = ""

        // Add user message
        let userMsg = Message(role: .user, content: userMessage)
        messages.append(userMsg)

        isLoading = true
        error = nil

        do {
            // Select appropriate AI provider
            let provider = aiRouter.selectProvider(for: userMessage)

            // Build context about the project
            let projectContext = await buildProjectContext()

            // Build system prompt
            let promptBuilder = PromptBuilder(
                project: project,
                projectContext: projectContext
            )

            // Create AI request
            let aiMessages = [
                AIMessage(role: "system", content: promptBuilder.buildSystemPrompt()),
                AIMessage(role: "user", content: userMessage)
            ]

            let request = AIRequest(
                messages: aiMessages,
                modelSize: .strong,
                systemPrompt: promptBuilder.buildSystemPrompt()
            )

            // Send request to AI
            let response = try await provider.sendRequest(request)

            // Add assistant message
            let assistantMsg = Message(
                role: .assistant,
                content: response.content
            )
            messages.append(assistantMsg)

        } catch {
            self.error = error.localizedDescription
            let errorMsg = Message(
                role: .system,
                content: "Error: \(error.localizedDescription)"
            )
            messages.append(errorMsg)
        }

        isLoading = false
    }

    private func buildProjectContext() async -> String {
        do {
            let tree = try fileTools.getProjectStructure(at: project.path, maxDepth: 2)
            return "Project structure has \(project.fileCount) files in \(tree.name)"
        } catch {
            return ""
        }
    }
}
