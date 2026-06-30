import SwiftUI

// MARK: - Color Theme
extension Color {
    static let appBG       = Color(hex: "#0d0d14")
    static let appSurface  = Color(hex: "#1e1e2a")
    static let appSurface2 = Color(hex: "#252533")
    static let appGold     = Color(hex: "#f5c518")
    static let appGoldDark = Color(hex: "#d4a800")
    static let appMuted    = Color(hex: "#7a7a90")
    static let appMuted2   = Color(hex: "#4a4a62")

    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        self.init(
            red:   Double((int >> 16) & 0xFF) / 255,
            green: Double((int >> 8)  & 0xFF) / 255,
            blue:  Double( int        & 0xFF) / 255
        )
    }
}

extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h = String(h.dropFirst()) }
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        self.init(
            red:   CGFloat((rgb & 0xFF0000) >> 16) / 255,
            green: CGFloat((rgb & 0x00FF00) >>  8) / 255,
            blue:  CGFloat( rgb & 0x0000FF        ) / 255,
            alpha: alpha
        )
    }
}

// MARK: - Shared Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Shared Section Header
// Used across HomeView, CoursesView, and any future screen.
// - `action` is optional (defaults to empty — hides the button)
// - `onAction` trailing closure drives navigation
struct SectionHeader: View {
    let title: String
    var action: String = ""
    var onAction: () -> Void = {}

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            if !action.isEmpty {
                Button(action: onAction) {
                    HStack(spacing: 3) {
                        Text(action)
                            .font(.system(size: 12, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(.appGold)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }
}

// MARK: - Models
struct VideoLesson: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let duration: String
    let videoFileName: String?
    var isCompleted: Bool = false

    // Hashable conformance needed for .navigationDestination(item:)
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: VideoLesson, rhs: VideoLesson) -> Bool { lhs.id == rhs.id }
}

struct CourseSection: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let icon: String
    let accentHex: String
    let totalHours: String
    var lessons: [VideoLesson]
    var isExpanded: Bool = false
}

struct PracticeItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let isUnlocked: Bool
}

// MARK: - Course Data
struct CourseData {
    static func buildSections() -> [CourseSection] {
        [
            CourseSection(number:1,  title:"Quick Billing Guides",     icon:"🧾", accentHex:"#f5c518", totalHours:"0 hr 17 min", lessons:[
                VideoLesson(title:"POS Login",               duration:"2 min", videoFileName:"pos_login"),
                VideoLesson(title:"Register & Counter Open", duration:"3 min", videoFileName:"register_open"),
                VideoLesson(title:"Session Open",            duration:"2 min", videoFileName:"session_open"),
                VideoLesson(title:"Add Items to Cart",       duration:"3 min", videoFileName:"add_items"),
                VideoLesson(title:"Proceed to Cart",         duration:"2 min", videoFileName:"proceed_cart"),
                VideoLesson(title:"Checkout",                duration:"3 min", videoFileName:"checkout"),
                VideoLesson(title:"Invoice",                 duration:"2 min", videoFileName:"invoice"),
            ], isExpanded:true),
            CourseSection(number:2,  title:"Price List & Discount",    icon:"💰", accentHex:"#3ecf8e", totalHours:"0 hr 10 min", lessons:[
                VideoLesson(title:"Setting Up Price Lists",  duration:"4 min", videoFileName:nil),
                VideoLesson(title:"Applying Discounts",      duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Discount Rules & Limits", duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:3,  title:"Offline Bills",            icon:"📴", accentHex:"#4e9eff", totalHours:"0 hr 10 min", lessons:[
                VideoLesson(title:"What is Offline Mode?",   duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Creating Offline Bills",  duration:"4 min", videoFileName:nil),
                VideoLesson(title:"Syncing After Reconnect", duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:4,  title:"Orders",                   icon:"📦", accentHex:"#a78bfa", totalHours:"0 hr 9 min", lessons:[
                VideoLesson(title:"Creating an Order",       duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Order Page Walkthrough",  duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Order to Invoice",        duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:5,  title:"Returns & Refunds",        icon:"↩️", accentHex:"#f97316", totalHours:"0 hr 11 min", lessons:[
                VideoLesson(title:"Processing a Return",     duration:"4 min", videoFileName:nil),
                VideoLesson(title:"Refund Workflow",         duration:"4 min", videoFileName:nil),
                VideoLesson(title:"Partial Returns",         duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:6,  title:"Customer Handling",        icon:"🤝", accentHex:"#ec4899", totalHours:"0 hr 10 min", lessons:[
                VideoLesson(title:"Opening a Session",       duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Customer Communication",  duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Closing & Day End",       duration:"4 min", videoFileName:nil),
            ]),
            CourseSection(number:7,  title:"Background Sync",          icon:"🔄", accentHex:"#06b6d4", totalHours:"0 hr 7 min", lessons:[
                VideoLesson(title:"How Sync Works",          duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Troubleshooting Sync",    duration:"4 min", videoFileName:nil),
            ]),
            CourseSection(number:8,  title:"Register & Customisation", icon:"⚙️", accentHex:"#84cc16", totalHours:"0 hr 10 min", lessons:[
                VideoLesson(title:"Register Profile Setup",  duration:"4 min", videoFileName:nil),
                VideoLesson(title:"UI Customisation",        duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Role-Based Access",       duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:9,  title:"Connect Printer",          icon:"🖨️", accentHex:"#f59e0b", totalHours:"0 hr 11 min", lessons:[
                VideoLesson(title:"Bluetooth Printer Setup", duration:"3 min", videoFileName:nil),
                VideoLesson(title:"WiFi Printer Setup",      duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Test Print",              duration:"2 min", videoFileName:nil),
                VideoLesson(title:"Troubleshooting",         duration:"3 min", videoFileName:nil),
            ]),
            CourseSection(number:10, title:"Loyalty & Express",        icon:"⭐", accentHex:"#e879f9", totalHours:"0 hr 10 min", lessons:[
                VideoLesson(title:"Loyalty Points Setup",    duration:"4 min", videoFileName:nil),
                VideoLesson(title:"Redeeming Points",        duration:"3 min", videoFileName:nil),
                VideoLesson(title:"Express Checkout",        duration:"3 min", videoFileName:nil),
            ]),
        ]
    }
}
