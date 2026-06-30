import SwiftUI

// MARK: - PracticeView
struct PracticeView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedPractice: PracticeItem? = nil
    @State private var showLockAlert = false
    @State private var lockedName    = ""
    @State private var invoiceStep   = 0

    let practices: [PracticeItem] = [
        PracticeItem(icon:"🧾", title:"Invoice Practice",       isUnlocked:true),
        PracticeItem(icon:"↩️", title:"Returns & Refund",       isUnlocked:false),
        PracticeItem(icon:"📴", title:"Offline Bill Practice",  isUnlocked:false),
        PracticeItem(icon:"📊", title:"Reports & Day End",      isUnlocked:false),
        PracticeItem(icon:"💳", title:"Payment Methods",        isUnlocked:false),
        PracticeItem(icon:"🔐", title:"Session Management",     isUnlocked:false),
        PracticeItem(icon:"📦", title:"Orders Practice",        isUnlocked:false),
    ]

    var body: some View {
        VStack(spacing: 0) {

            // ── Nav bar ── background extends behind status bar, no safeTop() ──
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button(action: { selectedPractice = nil; invoiceStep = 0; dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.appSurface)
                            .cornerRadius(10)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(selectedPractice == nil ? "Practice" : selectedPractice!.title)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.white)
                        Text("Sharpen your billing skills")
                            .font(.system(size: 11))
                            .foregroundColor(.appMuted)
                    }
                    Spacer()
                    if selectedPractice != nil {
                        Button(action: { selectedPractice = nil; invoiceStep = 0 }) {
                            Text("All Practices")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.appGold)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 12)
                Divider().background(Color.appMuted2.opacity(0.25))
            }
            .background(Color(hex: "#0d0d14").ignoresSafeArea(edges: .top))

            // ── Content ───────────────────────────────────────────────────
            if selectedPractice?.title == "Invoice Practice" {
                InvoicePracticeFlow(step: $invoiceStep) {
                    selectedPractice = nil; invoiceStep = 0
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        // Info banner
                        HStack(spacing: 12) {
                            Image(systemName: "graduationcap.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.appGold)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Practice Makes Perfect")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Complete lessons first to unlock practice modules")
                                    .font(.system(size: 11))
                                    .foregroundColor(.appMuted)
                            }
                        }
                        .padding(16)
                        .background(Color.appSurface)
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.appGold.opacity(0.18), lineWidth: 1))
                        .cornerRadius(14)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                        ForEach(practices) { item in
                            PracticeCard(item: item) {
                                if item.isUnlocked { selectedPractice = item }
                                else { lockedName = item.title; showLockAlert = true }
                            }
                            .padding(.horizontal, 16)
                        }
                        Spacer().frame(height: 40)
                    }
                }
            }
        }
        .background(Color.appBG.ignoresSafeArea())
        .navigationBarHidden(true)
        .alert("Lesson Required", isPresented: $showLockAlert) {
            Button("Go to Courses") {}
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please complete the \"\(lockedName)\" lesson first, then come back to practice.")
        }
    }
}

// MARK: - Practice Card
struct PracticeCard: View {
    let item: PracticeItem
    let onTap: () -> Void

    private var accent: Color {
        switch item.title {
        case "Invoice Practice":      return Color(hex: "#f5c518")
        case "Returns & Refund":      return Color(hex: "#4e9eff")
        case "Offline Bill Practice": return Color(hex: "#a78bfa")
        case "Reports & Day End":     return Color(hex: "#3ecf8e")
        case "Payment Methods":       return Color(hex: "#f97316")
        case "Session Management":    return Color(hex: "#ec4899")
        case "Orders Practice":       return Color(hex: "#06b6d4")
        default:                      return Color(hex: "#f5c518")
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {

                // Left accent strip
                RoundedRectangle(cornerRadius: 3)
                    .fill(item.isUnlocked ? accent : Color.appMuted2.opacity(0.4))
                    .frame(width: 4)
                    .padding(.vertical, 14)
                    .padding(.leading, 14)

                // Icon tile
                ZStack {
                    RoundedRectangle(cornerRadius: 13)
                        .fill(item.isUnlocked ? accent.opacity(0.13) : Color.appSurface2)
                        .frame(width: 54, height: 54)
                    Text(item.icon)
                        .font(.system(size: 26))
                        .opacity(item.isUnlocked ? 1.0 : 0.25)
                }
                .padding(.leading, 12)

                // Text
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(item.isUnlocked ? .white : .appMuted)
                    HStack(spacing: 4) {
                        Circle()
                            .fill(item.isUnlocked ? accent : Color.appMuted2)
                            .frame(width: 5, height: 5)
                        Text(item.isUnlocked ? "Ready to practice" : "Complete lesson to unlock")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(item.isUnlocked ? accent : .appMuted)
                    }
                }
                .padding(.leading, 13)

                Spacer()

                // Action icon
                ZStack {
                    Circle()
                        .fill(item.isUnlocked ? accent.opacity(0.12) : Color.appSurface2)
                        .frame(width: 34, height: 34)
                    Image(systemName: item.isUnlocked ? "play.fill" : "lock.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(item.isUnlocked ? accent : .appMuted2)
                }
                .padding(.trailing, 16)
            }
            .frame(height: 82)
            .background(item.isUnlocked ? Color.appSurface : Color.appSurface.opacity(0.45))
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(item.isUnlocked ? accent.opacity(0.20) : Color.appMuted2.opacity(0.12), lineWidth: 1))
            .cornerRadius(16)
            .opacity(item.isUnlocked ? 1.0 : 0.6)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Invoice Practice Flow
struct InvoicePracticeFlow: View {
    @Binding var step: Int
    let onBack: () -> Void
    let stepTitles = ["Add Item","Verify Cart","Checkout","Payment"]
    let stepIcons  = ["plus.circle.fill","cart.fill","bag.fill","creditcard.fill"]
    @State private var itemName       = ""
    @State private var itemQty        = "1"
    @State private var itemPrice      = ""
    @State private var nameHighlight  = false
    @State private var priceHighlight = false
    @State private var showSuccess    = false
    var grandTotal: Double { (Double(itemPrice) ?? 0) * 1.05 }

    var body: some View {
        VStack(spacing: 0) {
            // Step bar
            HStack(spacing: 0) {
                ForEach(0..<stepTitles.count, id: \.self) { i in
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(i <= step ? Color.appGold : Color.appSurface2)
                                .frame(width: 28, height: 28)
                            Image(systemName: stepIcons[i])
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(i <= step ? .black : .appMuted)
                        }
                        Text(stepTitles[i])
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(i <= step ? .appGold : .appMuted)
                    }
                    .frame(maxWidth: .infinity)
                    if i < stepTitles.count - 1 {
                        Rectangle()
                            .fill(i < step ? Color.appGold : Color.appSurface2)
                            .frame(height: 2)
                            .padding(.bottom, 18)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color.appSurface)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    switch step {
                    case 0: addItemStep
                    case 1: cartStep
                    case 2: checkoutStep
                    case 3: paymentStep
                    default: EmptyView()
                    }
                }
                .padding(20)
            }
        }
    }

    var addItemStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Add an Item").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            pField("Item Name *",  text: $itemName,  placeholder: "e.g. Milk 1L",  highlight: nameHighlight)
            pField("Quantity",     text: $itemQty,   placeholder: "1",              kb: .numberPad)
            pField("Price *",      text: $itemPrice, placeholder: "0.00",           kb: .decimalPad, highlight: priceHighlight)
            actionBtn("Add to Cart →") {
                nameHighlight  = itemName.trimmingCharacters(in: .whitespaces).isEmpty
                priceHighlight = itemPrice.trimmingCharacters(in: .whitespaces).isEmpty
                if !nameHighlight && !priceHighlight { step = 1 }
            }
            Button(action: onBack) {
                Text("← Back to Practice List").font(.system(size: 13)).foregroundColor(.appMuted)
            }
        }
    }

    var cartStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Verify Cart").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            VStack(spacing: 0) {
                tRow("Item",       itemName)
                Divider().background(Color.appMuted2.opacity(0.3))
                tRow("Qty",        itemQty)
                Divider().background(Color.appMuted2.opacity(0.3))
                tRow("Unit Price", "$\(itemPrice)")
                Divider().background(Color.appMuted2.opacity(0.5))
                HStack {
                    Text("Total").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                    Spacer()
                    Text("$\(itemPrice)").font(.system(size: 16, weight: .black)).foregroundColor(.appGold)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .background(Color.appSurface).cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.appMuted2.opacity(0.3), lineWidth: 1))
            actionBtn("Proceed to Checkout →") { step = 2 }
            Button(action: { step = 0 }) {
                Text("← Edit").font(.system(size: 13)).foregroundColor(.appMuted)
            }
        }
    }

    var checkoutStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Checkout Summary").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            VStack(spacing: 0) {
                tRow("Sub Total", "$\(itemPrice)")
                Divider().background(Color.appMuted2.opacity(0.3))
                tRow("Tax (5%)", String(format: "$%.2f", (Double(itemPrice) ?? 0) * 0.05))
                Divider().background(Color.appMuted2.opacity(0.5))
                HStack {
                    Text("Grand Total").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                    Spacer()
                    Text(String(format: "$%.2f", grandTotal))
                        .font(.system(size: 17, weight: .black)).foregroundColor(.appGold)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .background(Color.appSurface).cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.appMuted2.opacity(0.3), lineWidth: 1))
            actionBtn("Select Payment Method →") { step = 3 }
        }
    }

    var paymentStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Select Payment").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            ForEach(["💳  Card / Terminal","💵  Cash","📱  UPI / QR Scan","🏦  Bank Transfer"], id: \.self) { m in
                Button(action: { showSuccess = true }) {
                    HStack {
                        Text(m).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.appMuted)
                    }
                    .padding(16).background(Color.appSurface)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.appGold.opacity(0.18), lineWidth: 1))
                    .cornerRadius(14)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .alert("🎉 Practice Complete!", isPresented: $showSuccess) {
            Button("Practice Again") { step = 0; itemName = ""; itemQty = "1"; itemPrice = "" }
            Button("Back to List", role: .cancel) { onBack() }
        } message: {
            Text("Great job! You completed the full billing flow. Keep practising to get faster!")
        }
    }

    func pField(_ label: String, text: Binding<String>, placeholder: String,
                kb: UIKeyboardType = .default, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(highlight ? Color(hex: "#FF4444") : .appMuted)
            TextField(placeholder, text: text)
                .keyboardType(kb).foregroundColor(.white).padding(13)
                .background(Color.appSurface)
                .overlay(RoundedRectangle(cornerRadius: 11)
                    .stroke(highlight ? Color(hex: "#FF4444") : Color.appMuted2,
                            lineWidth: highlight ? 1.5 : 1))
                .cornerRadius(11)
        }
    }

    func actionBtn(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.appBG)
                .frame(maxWidth: .infinity).padding(.vertical, 15)
                .background(LinearGradient(colors: [.appGold, .appGoldDark],
                                           startPoint: .leading, endPoint: .trailing))
                .cornerRadius(13)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    func tRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.system(size: 13)).foregroundColor(.appMuted)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
        }
        .padding(.horizontal, 16).padding(.vertical, 11)
    }
}

// MARK: - ProfileView
struct ProfileView: View {
    @ObservedObject private var userStore = UserStore.shared
    @Environment(\.dismiss) var dismiss

    @State private var editing        = false
    @State private var tempFirst      = ""
    @State private var tempLast       = ""
    @State private var tempEmail      = ""
    @State private var firstHighlight = false
    @State private var emailHighlight = false
    @State private var showLogout     = false

    let menuItems: [(icon:String, title:String, sub:String, accent:String)] = [
        ("bell.fill",           "Notifications",  "Lesson reminders",      "#4e9eff"),
        ("questionmark.circle", "Help & Support", "FAQ and store manager", "#a78bfa"),
        ("info.circle",         "About Valar",    "Version 1.0.0 · Demo",  "#7a7a90"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            profileNavBar
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    avatarSection
                        .padding(.top, 24)
                        .padding(.bottom, 6)
                    if editing {
                        editForm
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 8)
                    } else {
                        identityReadView.padding(.bottom, 4)
                    }
                    statsBar
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    menuList
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    logoutButton
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 56)
                }
            }
        }
        .background(Color.appBG.ignoresSafeArea())
        .navigationBarHidden(true)
        .alert("Log Out?", isPresented: $showLogout) {
            Button("Log Out", role: .destructive) {
                SessionManager.shared.logOut()
                AppRouter.shared.showSignIn()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You will be returned to the sign in screen.")
        }
    }

    // ── Nav bar ── no ZStack, no safeTop() ────────────────────────────────
    private var profileNavBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.appSurface)
                        .cornerRadius(10)
                }
                Text("Profile")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                if !editing {
                    Button(action: {
                        tempFirst = userStore.firstName
                        tempLast  = userStore.lastName
                        tempEmail = userStore.email
                        firstHighlight = false
                        emailHighlight = false
                        editing = true
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "pencil").font(.system(size: 11, weight: .semibold))
                            Text("Edit").font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(.appGold)
                        .padding(.horizontal, 13).padding(.vertical, 7)
                        .background(Color.appGold.opacity(0.10))
                        .overlay(Capsule().stroke(Color.appGold.opacity(0.28), lineWidth: 1))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 12)
            Divider().background(Color.appMuted2.opacity(0.25))
        }
        .background(Color(hex: "#0d0d14").ignoresSafeArea(edges: .top))
    }

    private var avatarSection: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [.appGold, .appGoldDark],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 86, height: 86)
            Text(userStore.initials)
                .font(.system(size: 28, weight: .black))
                .foregroundColor(.appBG)
                .animation(.easeInOut(duration: 0.2), value: userStore.initials)
        }
        .overlay(Circle().stroke(Color.appGold.opacity(0.35), lineWidth: 2.5))
        .shadow(color: Color.appGold.opacity(0.18), radius: 14, y: 6)
    }

    private var identityReadView: some View {
        VStack(spacing: 4) {
            Text(userStore.fullName)
                .font(.system(size: 21, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 10)
                .animation(.easeInOut(duration: 0.2), value: userStore.fullName)
            Text(userStore.role)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.appMuted)
            if !userStore.email.isEmpty {
                Text(userStore.email)
                    .font(.system(size: 12))
                    .foregroundColor(.appMuted)
                    .padding(.top, 1)
                    .animation(.easeInOut(duration: 0.2), value: userStore.email)
            }
        }
    }

    private var editForm: some View {
        VStack(spacing: 13) {
            pField("First Name *",         text: $tempFirst, highlight: firstHighlight)
            pField("Last Name (optional)", text: $tempLast)
            pField("Email *",              text: $tempEmail, kb: .emailAddress, highlight: emailHighlight)
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("Designation").font(.system(size: 12, weight: .semibold)).foregroundColor(.appMuted)
                    Spacer()
                    Text("🔒 Set by manager").font(.system(size: 10)).foregroundColor(.appMuted2)
                }
                HStack {
                    Text(userStore.role).font(.system(size: 14)).foregroundColor(.appMuted)
                    Spacer()
                    Image(systemName: "lock.fill").font(.system(size: 11)).foregroundColor(.appMuted2)
                }
                .padding(13)
                .background(Color.appSurface2)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.appMuted2.opacity(0.35), lineWidth: 1))
                .cornerRadius(11)
            }
            HStack(spacing: 11) {
                Button("Cancel") {
                    editing = false; firstHighlight = false; emailHighlight = false
                }
                .font(.system(size: 14, weight: .semibold)).foregroundColor(.appMuted)
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(Color.appSurface)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.appMuted2.opacity(0.5), lineWidth: 1))
                .cornerRadius(12)

                Button("Save Changes") {
                    let cleanFirst = tempFirst.trimmingCharacters(in: .whitespaces)
                    let cleanEmail = tempEmail.trimmingCharacters(in: .whitespaces)
                    firstHighlight = cleanFirst.isEmpty
                    emailHighlight = cleanEmail.isEmpty
                    guard !firstHighlight && !emailHighlight else { return }
                    userStore.firstName = cleanFirst
                    userStore.lastName  = tempLast.trimmingCharacters(in: .whitespaces)
                    userStore.email     = cleanEmail
                    editing = false
                }
                .font(.system(size: 14, weight: .bold)).foregroundColor(.appBG)
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(Color.appGold).cornerRadius(12)
                .shadow(color: Color.appGold.opacity(0.22), radius: 6, y: 3)
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    private var statsBar: some View {
        HStack(spacing: 0) {
            statCol(value: "1",   label: "Sections\nDone",    accent: "#3ecf8e")
            Rectangle().fill(Color.appMuted2.opacity(0.3)).frame(width: 1, height: 36)
            statCol(value: "1",   label: "Practice\nDone",    accent: "#f5c518")
            Rectangle().fill(Color.appMuted2.opacity(0.3)).frame(width: 1, height: 36)
            statCol(value: "45%", label: "Overall\nProgress", accent: "#4e9eff")
        }
        .padding(.vertical, 16)
        .background(Color.appSurface)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.appMuted2.opacity(0.20), lineWidth: 1))
        .cornerRadius(16)
    }

    private var menuList: some View {
        VStack(spacing: 0) {
            ForEach(Array(menuItems.enumerated()), id: \.element.title) { idx, item in
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: item.accent).opacity(0.12))
                                .frame(width: 40, height: 40)
                            Image(systemName: item.icon)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color(hex: item.accent))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                            Text(item.sub).font(.system(size: 11)).foregroundColor(.appMuted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold)).foregroundColor(.appMuted2)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 14)
                    .background(Color.appSurface)
                    if idx < menuItems.count - 1 {
                        Divider().background(Color.appMuted2.opacity(0.18)).padding(.leading, 70)
                    }
                }
            }
        }
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.appMuted2.opacity(0.18), lineWidth: 1))
    }

    private var logoutButton: some View {
        Button(action: { showLogout = true }) {
            HStack(spacing: 9) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 14, weight: .medium))
                Text("Log Out").font(.system(size: 15, weight: .bold))
            }
            .foregroundColor(Color(hex: "#FF4444"))
            .frame(maxWidth: .infinity).padding(.vertical, 15)
            .background(Color(hex: "#FF4444").opacity(0.08))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "#FF4444").opacity(0.20), lineWidth: 1))
            .cornerRadius(14)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private func pField(_ label: String, text: Binding<String>,
                        kb: UIKeyboardType = .default, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.system(size: 12, weight: .semibold))
                .foregroundColor(highlight ? Color(hex: "#FF4444") : .appMuted)
            TextField("", text: text).keyboardType(kb).foregroundColor(.white).padding(13)
                .background(Color.appSurface)
                .overlay(RoundedRectangle(cornerRadius: 11)
                    .stroke(highlight ? Color(hex: "#FF4444") : Color.appMuted2,
                            lineWidth: highlight ? 1.5 : 1))
                .cornerRadius(11)
        }
    }

    private func statCol(value: String, label: String, accent: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 19, weight: .black)).foregroundColor(Color(hex: accent))
            Text(label).font(.system(size: 10, weight: .semibold)).foregroundColor(.appMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
