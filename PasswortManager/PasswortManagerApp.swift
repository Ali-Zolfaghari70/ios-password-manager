import SwiftUI

@main
struct PasswortManagerApp: App {
    @State private var viewModel = PasswordListViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
