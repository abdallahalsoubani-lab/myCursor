import SwiftUI

struct ProjectPickerView: View {
    @Binding var selectedProject: Project?
    @State private var isPickingFolder = false

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "folder.badge.questionmark")
                    .font(.system(size: 64))
                    .foregroundColor(.blue)

                Text("Select a Project")
                    .font(.title)

                Text("Choose a project folder to begin. The app will detect the project type automatically.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()

            Button(action: {
                isPickingFolder = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "folder")
                    Text("Choose Project Folder")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .padding(.horizontal)

            VStack(spacing: 8) {
                Text("Supported Projects:")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                HStack(spacing: 16) {
                    ProjectTypeIcon(type: .xcodeIOS)
                    ProjectTypeIcon(type: .nodejs)
                    ProjectTypeIcon(type: .python)
                    ProjectTypeIcon(type: .rust)
                    ProjectTypeIcon(type: .swiftPackage)
                    Spacer()
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                .padding(.horizontal)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .fileImporter(
            isPresented: $isPickingFolder,
            allowedContentTypes: [.folder],
            onCompletion: { result in
                handleFolderSelection(result)
            }
        )
    }

    private func handleFolderSelection(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            let path = url.path
            let analyzer = ProjectAnalyzer.shared
            let projectInfo = analyzer.detectProjectType(at: path)

            let project = Project(
                name: (path as NSString).lastPathComponent,
                path: path,
                type: projectInfo.type,
                frameworks: projectInfo.frameworks,
                buildCommands: projectInfo.buildCommands,
                testCommands: projectInfo.testCommands
            )

            selectedProject = project

        case .failure(let error):
            print("Error selecting folder: \(error)")
        }
    }
}

struct ProjectTypeIcon: View {
    let type: ProjectType

    var body: some View {
        VStack(spacing: 4) {
            Text(type.icon)
                .font(.title2)

            Text(type.displayName)
                .font(.caption2)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProjectPickerView(selectedProject: .constant(nil))
}
