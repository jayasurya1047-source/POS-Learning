import SwiftUI
import AVKit

// MARK: - CoursesView
struct CoursesView: View {
    var scrollToSection: Int? = nil
    @State private var sections: [CourseSection] = CourseData.buildSections()
    @State private var showComingSoon = false
    @State private var selectedLesson: VideoLesson? = nil   // drives navigation to player
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {

            // ── Static header ─────────────────────────────────────────────
            coursesNavBar

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // Progress banner
                        progressBanner
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                        ForEach(Array(sections.enumerated()), id: \.element.id) { idx, section in
                            CourseSectionRow(
                                section: section,
                                onToggle: { sections[idx].isExpanded.toggle() },
                                onVideoTap: { lesson in
                                    if lesson.videoFileName != nil {
                                        SessionManager.shared.hasStartedVideo = true
                                        selectedLesson = lesson   // navigate to player
                                    } else {
                                        showComingSoon = true
                                    }
                                }
                            )
                            .id("sec_\(section.number)")
                        }

                        Spacer().frame(height: 40)
                    }
                }
                .onAppear {
                    if let target = scrollToSection {
                        if let idx = sections.firstIndex(where: { $0.number == target }) {
                            sections[idx].isExpanded = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation { proxy.scrollTo("sec_\(target)", anchor: .top) }
                        }
                    }
                }
            }
        }
        .background(Color.appBG.ignoresSafeArea())
        .navigationBarHidden(true)
        // ── Navigate to VideoPlayerView when a lesson is selected ──────────
        .navigationDestination(item: $selectedLesson) { lesson in
            VideoPlayerView(lesson: lesson)
        }
        .alert("Coming Soon", isPresented: $showComingSoon) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This video will be added shortly. Stay tuned!")
        }
    }

    // ── Nav bar ────────────────────────────────────────────────────────────
    private var coursesNavBar: some View {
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
                VStack(alignment: .leading, spacing: 1) {
                    Text("Courses")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Text("10 sections  ·  Valar POS Training")
                        .font(.system(size: 11))
                        .foregroundColor(.appMuted)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 12)
            Divider().background(Color.appMuted2.opacity(0.25))
        }
        .background(Color(hex: "#0d0d14").ignoresSafeArea(edges: .top))
    }

    // ── Progress banner ────────────────────────────────────────────────────
    private var progressBanner: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Overall Progress")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Text("Section 1 in progress · 4 of 7 lessons done")
                    .font(.system(size: 11))
                    .foregroundColor(.appMuted)
            }
            Spacer()
            // Ring
            ZStack {
                Circle().stroke(Color.appSurface2, lineWidth: 4)
                    .frame(width: 46, height: 46)
                Circle().trim(from: 0, to: 0.15)
                    .stroke(Color.appGold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 46, height: 46)
                    .rotationEffect(.degrees(-90))
                Text("15%")
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(.appGold)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(Color.appMuted2.opacity(0.22), lineWidth: 1))
        .cornerRadius(16)
    }

}

// MARK: - VideoPlayerView
// Full-screen video player that opens when a lesson is tapped.
// Drop the .mp4 file into the Xcode bundle and it plays automatically.
struct VideoPlayerView: View {
    let lesson: VideoLesson
    @Environment(\.dismiss) var dismiss
    @State private var player: AVPlayer? = nil

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.ignoresSafeArea()

            if let player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
            } else {
                // Placeholder when the video file isn't in the bundle yet
                VStack(spacing: 16) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 52))
                        .foregroundColor(.appGold.opacity(0.6))
                    Text(lesson.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text("Add \"\(lesson.videoFileName ?? "video").mp4\" to your Xcode bundle to play this lesson.")
                        .font(.system(size: 13))
                        .foregroundColor(.appMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Back button — sits in safe area naturally via .safeAreaInset
            Button(action: {
                player?.pause()
                dismiss()
            }) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.55))
                        .frame(width: 40, height: 40)
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(.leading, 16)
            .padding(.top, 8)
        }
        .navigationBarHidden(true)
        .onAppear  { setupPlayer() }
        .onDisappear { player?.pause() }
    }

    private func setupPlayer() {
        guard let fileName = lesson.videoFileName,
              let url = Bundle.main.url(forResource: fileName, withExtension: "mp4")
        else { return }
        let p = AVPlayer(url: url)
        p.play()
        player = p
    }
}

// MARK: - Section Row
struct CourseSectionRow: View {
    let section: CourseSection
    let onToggle: () -> Void
    let onVideoTap: (VideoLesson) -> Void

    var completedCount: Int { section.lessons.filter { $0.isCompleted }.count }

    var body: some View {
        VStack(spacing: 0) {

            // Section header button
            Button(action: onToggle) {
                HStack(spacing: 13) {
                    // Icon tile
                    ZStack {
                        RoundedRectangle(cornerRadius: 11)
                            .fill(Color.appSurface2)
                            .frame(width: 44, height: 44)
                            .overlay(RoundedRectangle(cornerRadius: 11)
                                .stroke(Color(hex: section.accentHex).opacity(0.32), lineWidth: 1.5))
                        Text(section.icon).font(.system(size: 21))
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Section \(section.number)")
                            .font(.system(size: 9.5, weight: .bold))
                            .kerning(0.9)
                            .foregroundColor(Color(hex: section.accentHex))
                        Text(section.title)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(section.lessons.count) lessons  ·  \(section.totalHours)  ·  \(completedCount)/\(section.lessons.count) done")
                            .font(.system(size: 11))
                            .foregroundColor(.appMuted)
                    }

                    Spacer()

                    Image(systemName: section.isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.appMuted)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.appSurface)
            }
            .buttonStyle(ScaleButtonStyle())

            // Expanded lessons
            if section.isExpanded {
                VStack(spacing: 0) {
                    ForEach(section.lessons) { lesson in
                        Button(action: { onVideoTap(lesson) }) {
                            HStack(spacing: 13) {
                                // Status circle
                                ZStack {
                                    Circle()
                                        .fill(lesson.isCompleted
                                              ? Color(hex: "#3ecf8e").opacity(0.12)
                                              : Color.appSurface2)
                                        .frame(width: 36, height: 36)
                                    Image(systemName: lesson.isCompleted
                                          ? "checkmark"
                                          : (lesson.videoFileName != nil ? "play.fill" : "lock.fill"))
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(
                                            lesson.isCompleted
                                            ? Color(hex: "#3ecf8e")
                                            : (lesson.videoFileName != nil
                                               ? Color(hex: section.accentHex)
                                               : .appMuted)
                                        )
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lesson.title)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(lesson.videoFileName != nil ? .white : .appMuted)
                                    Text(lesson.duration)
                                        .font(.system(size: 11))
                                        .foregroundColor(.appMuted)
                                }

                                Spacer()

                                if lesson.videoFileName != nil {
                                    Image(systemName: "play.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: section.accentHex).opacity(0.85))
                                } else {
                                    Text("Soon")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.appMuted)
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(Color.appSurface2)
                                        .cornerRadius(6)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(hex: "#16161e"))
                        }
                        .buttonStyle(ScaleButtonStyle())

                        Divider()
                            .background(Color.appMuted2.opacity(0.12))
                            .padding(.leading, 65)
                    }
                }
            }

            Divider().background(Color.appMuted2.opacity(0.22))
        }
    }
}
