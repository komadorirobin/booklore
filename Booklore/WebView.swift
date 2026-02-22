import SwiftUI
import WebKit
import Combine

class WebViewModel: ObservableObject {
    let webView: WKWebView

    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var pageTitle = ""
    @Published var currentURL: URL?

    private var observers: [NSKeyValueObservation] = []

    init() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        self.webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black

        setupObservers()
    }

    private func setupObservers() {
        observers.append(
            webView.observe(\.canGoBack, options: .new) { [weak self] _, change in
                DispatchQueue.main.async {
                    self?.canGoBack = change.newValue ?? false
                }
            }
        )
        observers.append(
            webView.observe(\.canGoForward, options: .new) { [weak self] _, change in
                DispatchQueue.main.async {
                    self?.canGoForward = change.newValue ?? false
                }
            }
        )
        observers.append(
            webView.observe(\.isLoading, options: .new) { [weak self] _, change in
                DispatchQueue.main.async {
                    self?.isLoading = change.newValue ?? false
                }
            }
        )
        observers.append(
            webView.observe(\.title, options: .new) { [weak self] _, change in
                DispatchQueue.main.async {
                    self?.pageTitle = change.newValue as? String ?? ""
                }
            }
        )
        observers.append(
            webView.observe(\.url, options: .new) { [weak self] _, change in
                DispatchQueue.main.async {
                    self?.currentURL = change.newValue as? URL
                }
            }
        )
    }

    func loadURL(_ url: URL) {
        webView.load(URLRequest(url: url))
    }

    func goBack() {
        webView.goBack()
    }

    func goForward() {
        webView.goForward()
    }

    func reload() {
        webView.reload()
    }

    func stopLoading() {
        webView.stopLoading()
    }
}

struct WebViewContainer: UIViewRepresentable {
    @ObservedObject var viewModel: WebViewModel

    func makeUIView(context: Context) -> WKWebView {
        return viewModel.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
