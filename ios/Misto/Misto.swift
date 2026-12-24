import UIKit
import WebKit
import AuthenticationServices

// Misto Games na iPhone'a i iPada: gra jest w pliku gra/index.html w środku aplikacji.
@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        application.isIdleTimerDisabled = true
        return true
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let game = GameController()

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        if let link = options.urlContexts.first?.url { game.openLink(link) }
        let w = UIWindow(windowScene: scene)
        w.rootViewController = game
        w.makeKeyAndVisible()
        window = w
    }

    func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
        if let link = contexts.first?.url { game.openLink(link) }
    }
}

/// Podaje pliki gry pod stałym adresem gra://misto/, żeby zapis postępów zostawał między uruchomieniami.
final class GameFiles: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url,
              let file = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "gra"),
              url.path == "/" || url.path == "/index.html",
              let data = try? Data(contentsOf: file),
              let head = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                         headerFields: ["Content-Type": "text/html; charset=utf-8"]) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        task.didReceive(head)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

final class GameController: UIViewController, WKScriptMessageHandler, ASWebAuthenticationPresentationContextProviding {
    private var web: WKWebView!
    private var login: ASWebAuthenticationSession?
    private var pending: String?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        let navy = UIColor(red: 20 / 255, green: 26 / 255, blue: 107 / 255, alpha: 1)
        view.backgroundColor = navy
        let bridge = """
        window.MistoNative={copy:function(x){webkit.messageHandlers.misto.postMessage(['copy',x])},\
        share:function(x){webkit.messageHandlers.misto.postMessage(['share',x])},\
        open:function(x){webkit.messageHandlers.misto.postMessage(['open',x])}};
        """
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(GameFiles(), forURLScheme: "gra")
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.addUserScript(WKUserScript(source: bridge, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(self, name: "misto")
        web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = navy
        web.scrollView.backgroundColor = navy
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: safe.topAnchor),
            web.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: safe.trailingAnchor)
        ])
        load(pending ?? "")
    }

    private func load(_ query: String) {
        guard let url = URL(string: "gra://misto/index.html" + query) else { return }
        web.load(URLRequest(url: url))
    }

    /// misto://join/KOD otwiera party, misto://auth/KOD kończy logowanie.
    @discardableResult
    func openLink(_ url: URL) -> Bool {
        guard url.scheme == "misto", let host = url.host else { return false }
        let code = url.lastPathComponent
        let pattern = host == "auth" ? "^[0-9a-f]{32}$" : "^[A-Za-z0-9]{4,12}$"
        guard host == "auth" || host == "join",
              code.range(of: pattern, options: .regularExpression) != nil else { return false }
        let query = "?" + host + "=" + code
        if isViewLoaded { load(query) } else { pending = query }
        return true
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String], body.count == 2 else { return }
        switch body[0] {
        case "copy":
            UIPasteboard.general.string = body[1]
        case "share":
            let sheet = UIActivityViewController(activityItems: [body[1]], applicationActivities: nil)
            sheet.popoverPresentationController?.sourceView = view
            sheet.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            present(sheet, animated: true)
        case "open":
            guard let url = URL(string: body[1]), url.scheme == "https" else { return }
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: "misto") { [weak self] back, _ in
                if let back = back { self?.openLink(back) }
            }
            session.presentationContextProvider = self
            login = session
            session.start()
        default:
            break
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return view.window ?? ASPresentationAnchor()
    }
}
