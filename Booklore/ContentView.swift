import SwiftUI
import WebKit

struct ContentView: View {
    private let homeURL = URL(string: "http://100.109.152.110:8085/dashboard")!

    @StateObject private var viewModel = WebViewModel()
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                WebViewContainer(viewModel: viewModel)
                    .ignoresSafeArea()
            }
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        viewModel.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!viewModel.canGoBack)

                    Button {
                        viewModel.goForward()
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!viewModel.canGoForward)

                    Spacer()

                    Button {
                        if viewModel.isLoading {
                            viewModel.stopLoading()
                        } else {
                            viewModel.reload()
                        }
                    } label: {
                        Image(systemName: viewModel.isLoading ? "xmark" : "arrow.clockwise")
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarBackground(.hidden, for: .bottomBar)
        }
        .onAppear {
            viewModel.loadURL(homeURL)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = viewModel.currentURL {
                ShareSheet(activityItems: [url])
            }
        }
    }
}

// Share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
