import Foundation

struct PromptBuilder {
    let project: Project
    let projectContext: String
    let recentFiles: [String]

    init(project: Project, projectContext: String = "", recentFiles: [String] = []) {
        self.project = project
        self.projectContext = projectContext
        self.recentFiles = recentFiles
    }

    func buildSystemPrompt() -> String {
        """
        You are an expert AI coding agent specialized in software development.

        You have access to tools to analyze projects, modify files, run builds, and execute commands.

        IMPORTANT GUIDELINES:
        1. Always analyze the project structure first before making changes
        2. Generate comprehensive execution plans before implementing
        3. Propose changes as diffs before applying
        4. Use appropriate tools to verify your changes work
        5. Be cautious with file modifications - always show previews
        6. For build/test failures, analyze errors and iterate until fixed
        7. Never execute dangerous commands without explicit approval

        PROJECT CONTEXT:
        - Type: \(project.type.displayName)
        - Name: \(project.name)
        - Path: \(project.path)
        - Frameworks: \(project.frameworks.joined(separator: ", "))
        - Build Commands: \(project.buildCommands.joined(separator: ", "))

        \(!projectContext.isEmpty ? "Additional Context:\n\(projectContext)" : "")

        When proposing changes:
        - Be specific about file paths
        - Use unified diff format for modifications
        - Explain the reasoning for each change
        - Consider edge cases and error handling

        When executing commands:
        - Show the full command before executing
        - Wait for approval if unsafe
        - Stream output so the user can see progress
        - Handle errors gracefully
        """
    }

    func buildAnalysisPrompt(for task: String) -> String {
        """
        Please analyze the project and understand this task:

        TASK: \(task)

        Provide:
        1. Understanding of the task requirements
        2. Analysis of the current codebase structure
        3. Key files that will need to be modified
        4. Potential challenges or edge cases
        5. High-level approach to implement

        Be thorough but concise.
        """
    }

    func buildPlanningPrompt(for task: String, analysis: String) -> String {
        """
        Based on this analysis, create a detailed step-by-step execution plan:

        TASK: \(task)

        ANALYSIS:
        \(analysis)

        Provide a structured plan with these steps:
        1. Each step should be clear and specific
        2. Include which files will be modified
        3. Include any commands that need to be run
        4. Mark any steps that require user approval
        5. Estimate the number of iterations needed

        Format the plan as:
        STEP 1: [Description]
        - Action: [modify/create/delete/command]
        - Details: [Specific details]
        - Requires approval: [yes/no]

        STEP 2: ...etc
        """
    }

    func buildCodeGenerationPrompt(for step: String, context: String) -> String {
        """
        Based on the execution plan, generate the code changes for this step:

        STEP: \(step)

        FILE CONTEXT:
        \(context)

        Generate:
        1. Modified file content with proper syntax
        2. Use unified diff format for clarity
        3. Include comments for non-obvious changes
        4. Ensure proper indentation and formatting

        Only output the code/changes, no explanations.
        """
    }

    func buildErrorAnalysisPrompt(for error: String, buildLog: String) -> String {
        """
        Analyze these build/test errors and propose fixes:

        ERROR:
        \(error)

        BUILD LOG:
        \(buildLog)

        For each error:
        1. Identify the root cause
        2. Locate the problematic code
        3. Propose a fix with the exact code change
        4. Explain why this fix works

        Format as:
        ERROR: [Error message]
        FILE: [File path and line]
        CAUSE: [Root cause analysis]
        FIX: [Unified diff]
        EXPLANATION: [Why this works]
        """
    }

    func buildIterationPrompt(previousAttempt: String, result: String) -> String {
        """
        The previous attempt didn't fully work. Here's what happened:

        PREVIOUS APPROACH:
        \(previousAttempt)

        RESULT:
        \(result)

        Please:
        1. Analyze what went wrong
        2. Identify any issues with the previous approach
        3. Propose a revised approach
        4. Be more specific about implementation details
        """
    }
}
