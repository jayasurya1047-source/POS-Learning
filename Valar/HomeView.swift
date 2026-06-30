import SwiftUI
import Combine

// MARK: - HomeView
struct HomeView: View {
    @ObservedObject private var userStore = UserStore.shared
    @State private var animateCatBars = false
    @State private var selectedTab    = 0
    @State private var goToCourses    = false
    @State private var goToPractice   = false
    @State private var goToProfile    = false
    @State private var jumpToSection: Int? = nil
    private var hasStarted: Bool { SessionManager.shared.hasStartedVideo }

    let cats: [(icon:String, title:String, done:Int, total:Int, hrs:String, accent:String, bg:String, sec:Int)] = [
        ("🧾","Billing & Checkout", 4,7,"1 hr 17 min","#f5c518","#1c2219",1),
        ("📦","Orders",             0,3,"0 hr 9 min", "#a78bfa","#1d1a28",4),
        ("↩️","Returns & Refunds",  0,3,"0 hr 11 min","#4e9eff","#181f2e",5),
        ("🤝","Customer Handling",  0,3,"0 hr 10 min","#3ecf8e","#18241e",6),
        ("🖨️","Connect Printer",    0,4,"0 hr 11 min","#f59e0b","#221e16",9),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HomeHeader(userStore: userStore, goToProfile: $goToProfile)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // ── Hero Card ──────────────────────────────────────
                        Group {
                            if hasStarted {
                                ContinueHeroCard(goToCourses: $goToCourses)
                            } else {
                                StartHeroCard(goToCourses: $goToCourses)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 24)

                        // ── Training Categories ────────────────────────────
                        SectionHeader(title: "Training Categories", action: "View All") {
                            jumpToSection = nil; goToCourses = true
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                            spacing: 10
                        ) {
                            ForEach(Array(cats.enumerated()), id: \.offset) { i, c in
                                HomeCategoryCard(
                                    icon: c.icon, title: c.title,
                                    done: c.done, total: c.total, hrs: c.hrs,
                                    accent: c.accent, bg: c.bg,
                                    animate: $animateCatBars, delay: Double(i) * 0.11
                                ) { jumpToSection = c.sec; goToCourses = true }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 28)

                        // ── Quick Guides ───────────────────────────────────
                        SectionHeader(title: "Quick Counter Guides", action: "See All") {
                            jumpToSection = 1; goToCourses = true
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                        QuickGuidesRow(goToCourses: $goToCourses, jumpToSection: $jumpToSection)
                            .padding(.bottom, 108)
                    }
                }
            }
            .background(Color.appBG.ignoresSafeArea())
            .overlay(alignment: .bottom) {
                HomeBottomNav(
                    selected: $selectedTab,
                    goToCourses: $goToCourses,
                    goToPractice: $goToPractice,
                    goToProfile: $goToProfile
                )
            }
            .ignoresSafeArea(edges: .bottom)
            .onAppear {
                selectedTab = 0
                animateCatBars = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.easeOut(duration: 1.2).delay(0.1)) { animateCatBars = true }
                }
            }
            .navigationDestination(isPresented: $goToCourses)  { CoursesView(scrollToSection: jumpToSection) }
            .navigationDestination(isPresented: $goToPractice) { PracticeView() }
            .navigationDestination(isPresented: $goToProfile)  { ProfileView() }
        }
    }
}

// MARK: - Header
// Observes UserStore.shared directly so any profile edit is instantly reflected.
struct HomeHeader: View {
    @ObservedObject var userStore: UserStore          // ← live binding
    @Binding var goToProfile: Bool
    @State private var greeting  = HomeHeader.greet()
    @State private var greetIcon = HomeHeader.greetIcon()
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        // Use a plain VStack — the gradient background is applied as a .background()
        // so it naturally fills INCLUDING the safe area without double-counting safeTop().
        VStack(alignment: .leading, spacing: 0) {

            // ── Top row: brand pill + avatar ──────────────────────────────
            HStack(alignment: .center) {
                HStack(spacing: 5) {
                    Image(systemName: "storefront.fill")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(.appGold)
                    Text("Valar POS – Training")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.appGold)
                        .kerning(0.2)
                }
                .padding(.horizontal, 11).padding(.vertical, 6)
                .background(Color.appGold.opacity(0.10))
                .overlay(Capsule().stroke(Color.appGold.opacity(0.22), lineWidth: 1))
                .clipShape(Capsule())

                Spacer()

                Button(action: { goToProfile = true }) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [.appGold, .appGoldDark],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 42, height: 42)
                        Text(userStore.initials)
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(.appBG)
                    }
                    .overlay(Circle().stroke(Color.appGold.opacity(0.35), lineWidth: 1.5))
                    .shadow(color: Color.appGold.opacity(0.20), radius: 10, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.top, 10)  // small gap below status bar — SwiftUI places this after safe area

            Spacer().frame(height: 14)

            // ── Greeting ──────────────────────────────────────────────────
            HStack(spacing: 4) {
                Text(greeting)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.appMuted)
                Text(greetIcon).font(.system(size: 13))
            }
            .id(greeting)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .animation(.easeInOut(duration: 0.35), value: greeting)

            // Full name
            Text(userStore.fullName)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 3)
                .animation(.easeInOut(duration: 0.25), value: userStore.fullName)

            // Role badge
            Text(userStore.role)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.appGold)
                .kerning(0.3)
                .padding(.horizontal, 9).padding(.vertical, 4)
                .background(Color.appGold.opacity(0.11))
                .overlay(RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.appGold.opacity(0.20), lineWidth: 1))
                .cornerRadius(6)
                .padding(.top, 8)

            Spacer().frame(height: 16)
        }
        .padding(.horizontal, 22)
        // The gradient fills up into the safe area via the background extension
        .background(
            ZStack {
                LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                // Ambient glow
                Circle()
                    .fill(Color.appGold.opacity(0.07))
                    .frame(width: 260, height: 260)
                    .blur(radius: 60)
                    .offset(x: UIScreen.main.bounds.width - 30, y: -60)
            }
            .ignoresSafeArea(edges: .top)  // only the background extends behind status bar
        )
        .onAppear { refresh() }
        .onReceive(timer) { _ in refresh() }
    }

    private func refresh() {
        withAnimation(.easeInOut(duration: 0.4)) {
            greeting  = HomeHeader.greet()
            greetIcon = HomeHeader.greetIcon()
        }
    }

    private var bgColors: [Color] {
        switch HomeHeader.hour() {
        case 5..<12:  return [Color(hex:"#111118"),Color(hex:"#16201a"),Color(hex:"#1a2a1e")]
        case 12..<17: return [Color(hex:"#12100f"),Color(hex:"#1c1a10"),Color(hex:"#1e2010")]
        case 17..<21: return [Color(hex:"#0f1018"),Color(hex:"#14141e"),Color(hex:"#16181c")]
        default:      return [Color(hex:"#0a0a10"),Color(hex:"#0f0f16"),Color(hex:"#0f1014")]
        }
    }

    static func hour() -> Int { Calendar.current.component(.hour, from: Date()) }
    static func greet() -> String {
        switch hour() {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }
    static func greetIcon() -> String {
        switch hour() {
        case 5..<12:  return "☀️"
        case 12..<17: return "🌤️"
        case 17..<21: return "🌇"
        default:      return "🌙"
        }
    }
}

// MARK: - Start Hero Card
struct StartHeroCard: View {
    @Binding var goToCourses: Bool
    @State private var tapped = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Background decorative emoji
            Text("🖥️")
                .font(.system(size: 80))
                .opacity(0.06)
                .padding(.top, 10)
                .padding(.trailing, 10)

            VStack(alignment: .leading, spacing: 0) {
                // Eyebrow
                Text("BEGIN YOUR BILLING JOURNEY")
                    .font(.system(size: 9.5, weight: .bold))
                    .kerning(1.3)
                    .foregroundColor(Color.appGold.opacity(0.65))
                    .padding(.bottom, 10)

                // Headline
                Text("Everything you need\nat the counter")
                    .font(.system(size: 23, weight: .black))
                    .foregroundColor(.white)
                    .lineSpacing(3)
                    .padding(.bottom, 8)

                // Subtitle
                Text("Learn POS billing step by step — at your own pace.")
                    .font(.system(size: 13))
                    .foregroundColor(.appMuted)
                    .lineSpacing(2)
                    .padding(.bottom, 26)

                // CTA
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.15)) { tapped = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) { goToCourses = true }
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill").font(.system(size: 13, weight: .bold))
                        Text("Get Started").font(.system(size: 15, weight: .black))
                        Spacer()
                        Image(systemName: "arrow.right").font(.system(size: 13, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "#1A1A22"))
                    .padding(.horizontal, 20).padding(.vertical, 15)
                    .background(
                        LinearGradient(colors: [.appGold, .appGoldDark], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(13)
                    .shadow(color: Color.appGold.opacity(0.35), radius: 14, y: 6)
                }
                .buttonStyle(ScaleButtonStyle())
                .opacity(tapped ? 0.5 : 1.0)
                .animation(.easeInOut(duration: 0.15), value: tapped)
            }
            .padding(22)
        }
        .background(Color.appSurface)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.appGold.opacity(0.18), lineWidth: 1))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.45), radius: 20, y: 10)
    }
}

// MARK: - Continue Hero Card
struct ContinueHeroCard: View {
    @Binding var goToCourses: Bool
    @State private var animateBar = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // ── Top: info + ring ──────────────────────────────────────────
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("CONTINUE WHERE YOU LEFT OFF")
                        .font(.system(size: 9, weight: .bold))
                        .kerning(1.1)
                        .foregroundColor(Color.appGold.opacity(0.65))
                    Text("Quick Billing Guides")
                        .font(.system(size: 19, weight: .black))
                        .foregroundColor(.white)
                    Text("Section 1  ·  4 lessons left  ·  ~10 min")
                        .font(.system(size: 11.5))
                        .foregroundColor(.appMuted)
                }
                Spacer()

                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.appSurface2, lineWidth: 4.5)
                        .frame(width: 52, height: 52)
                    Circle()
                        .trim(from: 0, to: animateBar ? 0.45 : 0)
                        .stroke(Color.appGold, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                        .frame(width: 52, height: 52)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 1.1).delay(0.2), value: animateBar)
                    Text("45%")
                        .font(.system(size: 10.5, weight: .black))
                        .foregroundColor(.appGold)
                }
            }
            .padding(.bottom, 16)

            // ── Progress bar ──────────────────────────────────────────────
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 99).fill(Color.appSurface2).frame(height: 6)
                    RoundedRectangle(cornerRadius: 99)
                        .fill(LinearGradient(
                            colors: [.appGoldDark, .appGold],
                            startPoint: .leading, endPoint: .trailing))
                        .frame(width: animateBar ? geo.size.width * 0.45 : 0, height: 6)
                        .shadow(color: Color.appGold.opacity(0.4), radius: 4)
                        .animation(.easeOut(duration: 1.1).delay(0.2), value: animateBar)
                }
            }
            .frame(height: 6)
            .padding(.bottom, 18)

            // ── Resume button ─────────────────────────────────────────────
            HStack {
                Spacer()
                Button(action: { goToCourses = true }) {
                    HStack(spacing: 7) {
                        Image(systemName: "play.fill").font(.system(size: 11, weight: .bold))
                        Text("Resume").font(.system(size: 14, weight: .black))
                    }
                    .foregroundColor(Color(hex: "#1A1A22"))
                    .padding(.horizontal, 22).padding(.vertical, 12)
                    .background(Color.appGold)
                    .cornerRadius(11)
                    .shadow(color: Color.appGold.opacity(0.30), radius: 8, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .padding(20)
        .background(Color.appSurface)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.appGold.opacity(0.16), lineWidth: 1))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.40), radius: 18, y: 9)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { animateBar = true }
        }
    }
}

// MARK: - Category Card
struct HomeCategoryCard: View {
    let icon: String; let title: String
    let done: Int;    let total: Int; let hrs: String
    let accent: String; let bg: String
    @Binding var animate: Bool; let delay: Double
    let onTap: () -> Void

    var progress: Double { total > 0 ? Double(done) / Double(total) : 0 }

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                // Decorative glow circle
                Circle()
                    .fill(Color(hex: accent).opacity(0.07))
                    .frame(width: 72, height: 72)
                    .offset(x: 20, y: -20)

                VStack(alignment: .leading, spacing: 0) {
                    Text(icon).font(.system(size: 28)).padding(.bottom, 9)

                    Text(title)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 5)

                    Text("\(done)/\(total) lessons  ·  \(hrs)")
                        .font(.system(size: 10))
                        .foregroundColor(.appMuted)
                        .padding(.bottom, 12)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 99)
                                .fill(Color.appSurface2)
                                .frame(height: 4)
                            RoundedRectangle(cornerRadius: 99)
                                .fill(Color(hex: accent))
                                .frame(width: animate ? geo.size.width * progress : 0, height: 4)
                                .animation(.easeOut(duration: 1.1).delay(delay), value: animate)
                        }
                    }
                    .frame(height: 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
            }
            .background(Color(hex: bg))
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hex: accent).opacity(0.25), lineWidth: 1))
            .cornerRadius(16)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Quick Guides Row
struct QuickGuidesRow: View {
    @Binding var goToCourses: Bool
    @Binding var jumpToSection: Int?

    let guides: [(icon:String, title:String, dur:String, done:Bool)] = [
        ("🧾","POS Login",               "2 min", true),
        ("🖥️","Register & Counter Open", "3 min", false),
        ("🔐","Session Open",             "2 min", false),
        ("🛒","Add Items to Cart",        "3 min", false),
        ("🛍️","Proceed to Cart",          "2 min", false),
        ("✅","Checkout",                 "3 min", false),
        ("📄","Invoice",                  "2 min", false),
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(guides.enumerated()), id: \.offset) { _, g in
                    Button(action: { jumpToSection = 1; goToCourses = true }) {
                        VStack(alignment: .leading, spacing: 0) {

                            // Thumbnail area
                            ZStack(alignment: .bottomTrailing) {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(Color.appSurface2)
                                    .frame(height: 78)
                                Text(g.icon)
                                    .font(.system(size: 32))
                                    .offset(x: -10, y: -10)
                                // Duration badge
                                HStack(spacing: 3) {
                                    Image(systemName: "play.fill").font(.system(size: 7, weight: .bold))
                                    Text(g.dur).font(.system(size: 9, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 7).padding(.vertical, 4)
                                .background(Color.black.opacity(0.55))
                                .cornerRadius(99)
                                .padding(7)
                            }
                            .frame(height: 78)
                            .padding(.bottom, 10)

                            // Section label
                            Text("Section 1")
                                .font(.system(size: 9.5, weight: .bold))
                                .kerning(0.5)
                                .foregroundColor(.appGold)
                                .padding(.bottom, 3)

                            // Lesson title
                            Text(g.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(2)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Spacer()

                            // Done badge
                            if g.done {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark").font(.system(size: 8, weight: .black))
                                    Text("Done").font(.system(size: 10, weight: .black))
                                }
                                .foregroundColor(.black)
                                .padding(.horizontal, 9).padding(.vertical, 4)
                                .background(Color(hex:"#3ecf8e"))
                                .cornerRadius(99)
                            }
                        }
                        .frame(width: 146, height: 192)
                        .padding(12)
                        .background(Color.appSurface)
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.appMuted2.opacity(0.40), lineWidth: 1))
                        .cornerRadius(16)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - Bottom Nav
struct HomeBottomNav: View {
    @Binding var selected: Int
    @Binding var goToCourses: Bool
    @Binding var goToPractice: Bool
    @Binding var goToProfile: Bool

    let items = [
        ("house.fill",          "Home"),
        ("books.vertical.fill", "Courses"),
        ("target",              "Practice"),
        ("person.fill",         "Profile"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { i in
                Button(action: {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.7)) { selected = i }
                    switch i {
                    case 1: goToCourses  = true
                    case 2: goToPractice = true
                    case 3: goToProfile  = true
                    default: break
                    }
                }) {
                    VStack(spacing: 5) {
                        Image(systemName: items[i].0)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(selected == i ? .appGold : .appMuted2)
                            .scaleEffect(selected == i ? 1.08 : 1.0)
                            .animation(.spring(response: 0.28), value: selected)

                        Text(items[i].1)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(selected == i ? .appGold : .appMuted2)

                        Circle()
                            .fill(selected == i ? Color.appGold : Color.clear)
                            .frame(width: 4, height: 4)
                            .shadow(color: selected == i ? Color.appGold : .clear, radius: 4)
                            .animation(.easeInOut(duration: 0.2), value: selected)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(height: 82)
        .background(
            Color(hex: "#12121a")
                .opacity(0.97)
                .overlay(
                    Rectangle()
                        .fill(Color.appGold.opacity(0.08))
                        .frame(height: 1),
                    alignment: .top
                )
        )
        .ignoresSafeArea(edges: .bottom)
    }
}
