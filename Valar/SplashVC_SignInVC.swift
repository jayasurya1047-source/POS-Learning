import UIKit
import SwiftUI

// MARK: ─────────────────────────────────────────────────────────────────────
// SplashVC  — 1 second hold then routes via AppRouter
// ─────────────────────────────────────────────────────────────────────────
class SplashVC: UIViewController {

    private lazy var logoView: LearningLogoView = {
        let v = LearningLogoView()
        v.alpha = 0
        v.transform = CGAffineTransform(scaleX: 0.72, y: 0.72)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.text = "Valar"
        l.font = UIFont.systemFont(ofSize: 34, weight: .black)
        l.textColor = UIColor(hex: "#F5C518")
        l.textAlignment = .center
        l.alpha = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let tagLabel: UILabel = {
        let l = UILabel()
        l.text = "Anyone can bill. Let's learn together."
        l.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        l.textColor = UIColor(hex: "#888888")
        l.textAlignment = .center
        l.alpha = 0
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let dotsStack: UIStackView = {
        let s = UIStackView()
        s.axis = .horizontal; s.spacing = 10; s.alignment = .center
        s.alpha = 0; s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "#0F0F14")
        makeDots(); layout(); animate()
    }

    private func makeDots() {
        for _ in 0..<3 {
            let d = UIView()
            d.backgroundColor = UIColor(hex: "#F5C518").withAlphaComponent(0.55)
            d.layer.cornerRadius = 4
            d.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([d.widthAnchor.constraint(equalToConstant: 8),
                                          d.heightAnchor.constraint(equalToConstant: 8)])
            dotsStack.addArrangedSubview(d)
        }
    }

    private func layout() {
        [logoView, nameLabel, tagLabel, dotsStack].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            logoView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -55),
            logoView.widthAnchor.constraint(equalToConstant: 160),
            logoView.heightAnchor.constraint(equalToConstant: 160),
            nameLabel.topAnchor.constraint(equalTo: logoView.bottomAnchor, constant: 20),
            nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tagLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            tagLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dotsStack.topAnchor.constraint(equalTo: tagLabel.bottomAnchor, constant: 36),
            dotsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func animate() {
        UIView.animate(withDuration: 0.55, delay: 0.1,
                       usingSpringWithDamping: 0.65, initialSpringVelocity: 0.5) {
            self.logoView.alpha = 1; self.logoView.transform = .identity
        }
        UIView.animate(withDuration: 0.4, delay: 0.4) {
            self.nameLabel.alpha = 1; self.tagLabel.alpha = 1
        }
        UIView.animate(withDuration: 0.3, delay: 0.65) {
            self.dotsStack.alpha = 1
        } completion: { _ in self.pulseDots() }

        // Route after exactly 1 second
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            AppRouter.shared.routeAfterSplash()
        }
    }

    private func pulseDots() {
        for (i, d) in dotsStack.arrangedSubviews.enumerated() {
            UIView.animate(withDuration: 0.35, delay: Double(i) * 0.13,
                           options: [.autoreverse, .repeat, .allowUserInteraction]) {
                d.alpha = 1; d.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
            }
        }
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// SignInVC
// ─────────────────────────────────────────────────────────────────────────
class SignInVC: UIViewController {

    private let scrollView: UIScrollView = {
        let s = UIScrollView(); s.showsVerticalScrollIndicator = false
        s.alwaysBounceVertical = true; s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()
    private let contentView: UIView = {
        let v = UIView(); v.translatesAutoresizingMaskIntoConstraints = false; return v
    }()
    private lazy var logoView: LearningLogoView = {
        let v = LearningLogoView(); v.translatesAutoresizingMaskIntoConstraints = false; return v
    }()
    private let welcomeLabel: UILabel = {
        let l = UILabel()
        l.attributedText = NSAttributedString(string: "Welcome 👋", attributes: [
            .foregroundColor: UIColor(hex: "#F5C518"),
            .font: UIFont.systemFont(ofSize: 30, weight: .bold)
        ])
        l.textAlignment = .center; l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private let subtitleLabel: UILabel = {
        let l = UILabel()
        let full = "Anyone can bill. Let's learn together."
        let a = NSMutableAttributedString(string: full, attributes: [
            .foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 16)
        ])
        if let r = full.range(of: "Let's learn together.") {
            a.addAttributes([.foregroundColor: UIColor(hex: "#F5C518"),
                              .font: UIFont.systemFont(ofSize: 16, weight: .bold)],
                             range: NSRange(r, in: full))
        }
        l.attributedText = a; l.textAlignment = .center
        l.numberOfLines = 0; l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private lazy var emailBox: UIView    = inputBox()
    private let emailIcon: UIImageView   = icon("envelope")
    private let emailField: UITextField  = field("Enter your email",   keyboard: .emailAddress)
    private lazy var pwBox: UIView       = inputBox()
    private let pwIcon: UIImageView      = icon("lock.fill")
    private let pwField: UITextField     = {
        let t = field("Enter your password"); t.isSecureTextEntry = true; return t
    }()
    private let loginBtn: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Start Learning", for: .normal)
        b.setTitleColor(UIColor(hex: "#1A1A22"), for: .normal)
        b.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        b.backgroundColor = UIColor(hex: "#F5C518"); b.layer.cornerRadius = 14
        b.translatesAutoresizingMaskIntoConstraints = false; return b
    }()
    private let helpLabel: UILabel = {
        let l = UILabel(); l.text = "Need help? Ask your store manager"
        l.textColor = UIColor(hex: "#888888"); l.font = UIFont.systemFont(ofSize: 14)
        l.textAlignment = .center; l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "#0F0F14")
        navigationController?.setNavigationBarHidden(true, animated: false)
        buildUI(); bindActions(); keyboardObservers()
        emailField.delegate = self; pwField.delegate = self
    }
    deinit { NotificationCenter.default.removeObserver(self) }

    private func buildUI() {
        view.addSubview(scrollView); scrollView.addSubview(contentView)
        emailBox.addSubview(emailIcon); emailBox.addSubview(emailField)
        pwBox.addSubview(pwIcon);       pwBox.addSubview(pwField)
        [logoView,welcomeLabel,subtitleLabel,emailBox,pwBox,loginBtn,helpLabel]
            .forEach { contentView.addSubview($0) }
        let h: CGFloat = 58; let p: CGFloat = 32
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.heightAnchor),
            logoView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 70),
            logoView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoView.widthAnchor.constraint(equalToConstant: 200),
            logoView.heightAnchor.constraint(equalToConstant: 200),
            welcomeLabel.topAnchor.constraint(equalTo: logoView.bottomAnchor, constant: 24),
            welcomeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            welcomeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 10),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            emailBox.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
            emailBox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            emailBox.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            emailBox.heightAnchor.constraint(equalToConstant: h),
            emailIcon.leadingAnchor.constraint(equalTo: emailBox.leadingAnchor, constant: 18),
            emailIcon.centerYAnchor.constraint(equalTo: emailBox.centerYAnchor),
            emailIcon.widthAnchor.constraint(equalToConstant: 22),
            emailIcon.heightAnchor.constraint(equalToConstant: 22),
            emailField.leadingAnchor.constraint(equalTo: emailIcon.trailingAnchor, constant: 14),
            emailField.trailingAnchor.constraint(equalTo: emailBox.trailingAnchor, constant: -18),
            emailField.centerYAnchor.constraint(equalTo: emailBox.centerYAnchor),
            pwBox.topAnchor.constraint(equalTo: emailBox.bottomAnchor, constant: 16),
            pwBox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            pwBox.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            pwBox.heightAnchor.constraint(equalToConstant: h),
            pwIcon.leadingAnchor.constraint(equalTo: pwBox.leadingAnchor, constant: 18),
            pwIcon.centerYAnchor.constraint(equalTo: pwBox.centerYAnchor),
            pwIcon.widthAnchor.constraint(equalToConstant: 22),
            pwIcon.heightAnchor.constraint(equalToConstant: 22),
            pwField.leadingAnchor.constraint(equalTo: pwIcon.trailingAnchor, constant: 14),
            pwField.trailingAnchor.constraint(equalTo: pwBox.trailingAnchor, constant: -18),
            pwField.centerYAnchor.constraint(equalTo: pwBox.centerYAnchor),
            loginBtn.topAnchor.constraint(equalTo: pwBox.bottomAnchor, constant: 32),
            loginBtn.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            loginBtn.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            loginBtn.heightAnchor.constraint(equalToConstant: h),
            helpLabel.topAnchor.constraint(equalTo: loginBtn.bottomAnchor, constant: 20),
            helpLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            helpLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -40),
        ])
    }

    private func bindActions() {
        loginBtn.addTarget(self, action: #selector(tappedLogin), for: .touchUpInside)
        loginBtn.addTarget(self, action: #selector(btnDown(_:)), for: .touchDown)
        loginBtn.addTarget(self, action: #selector(btnUp(_:)), for: [.touchUpInside,.touchUpOutside,.touchCancel])
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(hideKB)))
    }

    @objc private func tappedLogin() {
        guard let em = emailField.text, !em.isEmpty else { alert("Please enter your email."); return }
        guard validEmail(em) else { alert("Please enter a valid email."); return }
        guard let pw = pwField.text, !pw.isEmpty else { alert("Please enter your password."); return }
        hideKB()
        loginBtn.isEnabled = false; loginBtn.setTitle("Loading...", for: .disabled)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self else { return }
            self.loginBtn.isEnabled = true; self.loginBtn.setTitle("Start Learning", for: .normal)
            if em == "jayasurya.g+01@gmail.com" && pw == "Learn@@12345" {
                SessionManager.shared.logIn()
                AppRouter.shared.showHome()
            } else {
                self.shake(self.emailBox); self.shake(self.pwBox)
                self.alert("Invalid email or password. Please try again.")
            }
        }
    }
    @objc private func btnDown(_ s: UIButton) {
        UIView.animate(withDuration: 0.1) { s.transform = CGAffineTransform(scaleX: 0.97, y: 0.97); s.alpha = 0.88 }
    }
    @objc private func btnUp(_ s: UIButton) {
        UIView.animate(withDuration: 0.12) { s.transform = .identity; s.alpha = 1 }
    }
    @objc private func hideKB() { view.endEditing(true) }

    private func shake(_ v: UIView) {
        let a = CAKeyframeAnimation(keyPath: "transform.translation.x")
        a.timingFunction = CAMediaTimingFunction(name: .linear)
        a.duration = 0.45; a.values = [0,-10,10,-8,8,-5,5,0]
        v.layer.add(a, forKey: "shake")
        v.layer.borderColor = UIColor(hex: "#FF4444").cgColor
        UIView.animate(withDuration: 0.15, delay: 0.45) { v.layer.borderColor = UIColor(hex: "#2A2A36").cgColor }
    }
    private func validEmail(_ e: String) -> Bool {
        NSPredicate(format: "SELF MATCHES %@", "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}").evaluate(with: e)
    }
    private func alert(_ msg: String) {
        let a = UIAlertController(title: nil, message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }

    private func keyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(kbUp(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(kbDown(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    @objc private func kbUp(_ n: Notification) {
        guard let f = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let d = n.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: d) { self.scrollView.contentInset.bottom = f.height + 20 }
    }
    @objc private func kbDown(_ n: Notification) {
        let d = n.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: d) { self.scrollView.contentInset = .zero }
    }

    // ── Factories
    private func inputBox() -> UIView {
        let v = UIView(); v.backgroundColor = UIColor(hex: "#1E1E26")
        v.layer.cornerRadius = 14; v.layer.borderWidth = 1
        v.layer.borderColor = UIColor(hex: "#2A2A36").cgColor
        v.translatesAutoresizingMaskIntoConstraints = false; return v
    }
    private static func field(_ ph: String, keyboard: UIKeyboardType = .default) -> UITextField {
        let t = UITextField()
        t.attributedPlaceholder = NSAttributedString(string: ph, attributes: [.foregroundColor: UIColor(hex: "#888888")])
        t.font = UIFont.systemFont(ofSize: 16); t.textColor = .white
        t.backgroundColor = .clear; t.keyboardType = keyboard
        t.autocapitalizationType = .none; t.autocorrectionType = .no
        t.translatesAutoresizingMaskIntoConstraints = false; return t
    }
    private static func icon(_ sys: String) -> UIImageView {
        let iv = UIImageView(image: UIImage(systemName: sys))
        iv.tintColor = UIColor(hex: "#888888"); iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false; return iv
    }
}
extension SignInVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ t: UITextField) -> Bool {
        if t == emailField { pwField.becomeFirstResponder() }
        else { t.resignFirstResponder(); tappedLogin() }
        return true
    }
}

// MARK: ─────────────────────────────────────────────────────────────────────
// LearningLogoView — monitor + book + floating squares drawn in code
// ─────────────────────────────────────────────────────────────────────────
final class LearningLogoView: UIView {
    private let yellow = UIColor(hex: "#F5C518"), dkGreen = UIColor(hex: "#2D4A3E")
    private let mdGreen = UIColor(hex: "#3A5E4E"), veryDark = UIColor(hex: "#0F0F14")
    override init(frame: CGRect) { super.init(frame: frame); backgroundColor = .clear; isOpaque = false }
    required init?(coder: NSCoder) { super.init(coder: coder); backgroundColor = .clear; isOpaque = false }
    override func draw(_ rect: CGRect) {
        let w = rect.width, h = rect.height
        yellow.setFill()
        for sq in [(w*0.58,h*0.02,w*0.095),(w*0.68,h*0.08,w*0.06),(w*0.74,h * -0.01,w*0.04)] {
            UIBezierPath(roundedRect: CGRect(x: sq.0, y: sq.1, width: sq.2, height: sq.2), cornerRadius: sq.2*0.18).fill()
        }
        let mW=w*0.74, mH=h*0.54, mX=(w-w*0.74)/2, mY=h*0.13
        let mR = CGRect(x: mX, y: mY, width: mW, height: mH)
        yellow.setFill(); UIBezierPath(roundedRect: mR, cornerRadius: 16).fill()
        veryDark.setFill(); UIBezierPath(roundedRect: mR.insetBy(dx: 8, dy: 8), cornerRadius: 11).fill()
        yellow.setFill()
        UIBezierPath(rect: CGRect(x: (w-w*0.11)/2, y: mY+mH-3, width: w*0.11, height: h*0.09)).fill()
        UIBezierPath(roundedRect: CGRect(x: (w-w*0.38)/2, y: mY+mH+h*0.09-5, width: w*0.38, height: h*0.042), cornerRadius: 6).fill()
        drawBook(in: mR.insetBy(dx: 8, dy: 8))
    }
    private func drawBook(in sr: CGRect) {
        let bx=sr.minX+sr.width*0.06, by=sr.minY+sr.height*0.08
        let bw=sr.width*0.88, bh=sr.height*0.80, cx=bx+bw*0.50, bot=by+bh
        let lp=UIBezierPath(); lp.move(to: CGPoint(x:cx,y:by+bh*0.06))
        lp.addCurve(to: CGPoint(x:bx,y:by+bh*0.04), controlPoint1: CGPoint(x:cx-bw*0.12,y:by-bh*0.04), controlPoint2: CGPoint(x:bx+bw*0.18,y:by-bh*0.02))
        lp.addLine(to: CGPoint(x:bx,y:bot*0.97)); lp.addLine(to: CGPoint(x:cx,y:bot)); lp.close(); dkGreen.setFill(); lp.fill()
        let rp=UIBezierPath(); rp.move(to: CGPoint(x:cx,y:by+bh*0.06))
        rp.addCurve(to: CGPoint(x:bx+bw,y:by+bh*0.04), controlPoint1: CGPoint(x:cx+bw*0.12,y:by-bh*0.04), controlPoint2: CGPoint(x:bx+bw*0.82,y:by-bh*0.02))
        rp.addLine(to: CGPoint(x:bx+bw,y:bot*0.97)); rp.addLine(to: CGPoint(x:cx,y:bot)); rp.close(); mdGreen.setFill(); rp.fill()
        let sp=UIBezierPath(); sp.move(to: CGPoint(x:cx,y:by+bh*0.06)); sp.addLine(to: CGPoint(x:cx,y:bot))
        sp.lineWidth=2.5; yellow.withAlphaComponent(0.55).setStroke(); sp.stroke()
        for area in [CGRect(x:bx+bw*0.06,y:by+bh*0.22,width:bw*0.38,height:bh*0.55),
                     CGRect(x:cx+bw*0.06,y:by+bh*0.22,width:bw*0.38,height:bh*0.55)] {
            let sp2=area.height/5; UIColor.white.withAlphaComponent(0.12).setStroke()
            for i in 1...4 { let y2=area.minY+sp2*CGFloat(i); let ln=UIBezierPath()
                ln.move(to: CGPoint(x:area.minX,y:y2)); ln.addLine(to: CGPoint(x:area.minX+(i==4 ? area.width*0.6:area.width),y:y2)); ln.lineWidth=1.5; ln.stroke() }
        }
    }
}
