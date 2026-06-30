import UIKit
import Combine
import SwiftUI
import Combine

// MARK: - SessionManager
final class SessionManager {
    static let shared = SessionManager()
    private init() {}

    private let loginKey    = "valar_is_logged_in"
    private let progressKey = "valar_has_started_video"

    var isLoggedIn: Bool {
        get { UserDefaults.standard.bool(forKey: loginKey) }
        set { UserDefaults.standard.set(newValue, forKey: loginKey) }
    }
    var hasStartedVideo: Bool {
        get { UserDefaults.standard.bool(forKey: progressKey) }
        set { UserDefaults.standard.set(newValue, forKey: progressKey) }
    }
    func logIn()  { isLoggedIn = true;  UserDefaults.standard.synchronize() }
    func logOut() { isLoggedIn = false; UserDefaults.standard.synchronize() }
}

// MARK: - AppRouter
final class AppRouter {
    static let shared = AppRouter()
    private init() {}

    func routeAfterSplash() {
        SessionManager.shared.isLoggedIn ? showHome() : showSignIn()
    }
    func showSignIn() {
        let nav = UINavigationController(rootViewController: SignInVC())
        nav.setNavigationBarHidden(true, animated: false)
        setRoot(nav)
    }
    func showHome() {
        let host = UIHostingController(rootView: HomeView())
        host.view.backgroundColor = UIColor(hex: "#0d0d14")
        setRoot(host)
    }
    private func setRoot(_ vc: UIViewController) {
        guard let window = (UIApplication.shared.delegate as? AppDelegate)?.window else { return }
        window.rootViewController = vc
        UIView.transition(with: window, duration: 0.38, options: .transitionCrossDissolve, animations: nil)
    }
}

// MARK: - UserStore
final class UserStore: ObservableObject {
    var objectWillChange = ObservableObjectPublisher()
    
    static let shared = UserStore()

    @Published var firstName: String {
        didSet { UserDefaults.standard.set(firstName, forKey: "valar_first_name") }
    }
    @Published var lastName: String {
        didSet { UserDefaults.standard.set(lastName, forKey: "valar_last_name") }
    }
    @Published var email: String {
        didSet { UserDefaults.standard.set(email, forKey: "valar_email") }
    }
    @Published var role: String = "Cashier"

    private init() {
        firstName = UserDefaults.standard.string(forKey: "valar_first_name") ?? "Alex"
        lastName  = UserDefaults.standard.string(forKey: "valar_last_name")  ?? "Johnson"
        email     = UserDefaults.standard.string(forKey: "valar_email")      ?? ""
    }

    var initials: String {
        let f = firstName.trimmingCharacters(in: .whitespaces).prefix(1).uppercased()
        let l = lastName.trimmingCharacters(in: .whitespaces).prefix(1).uppercased()
        return lastName.trimmingCharacters(in: .whitespaces).isEmpty ? String(f) : "\(f)\(l)"
    }
    var fullName: String {
        let l = lastName.trimmingCharacters(in: .whitespaces)
        return l.isEmpty ? firstName : "\(firstName) \(l)"
    }
}
