//
//  ScheduleView.swift
//  HCIdemo
//

import SwiftUI
import ImageIO

private struct ShortcutItem: Identifiable, Equatable {
    let id: UUID
    var title: String
    var url: String

    init(id: UUID = UUID(), title: String, url: String) {
        self.id = id
        self.title = title
        self.url = url
    }
}

struct ScheduleView: View {
    @State private var selectedItem: ScheduleItem?
    @State private var attendanceEditItem: ScheduleItem?
    @State private var directionItem: ScheduleItem?
    @State private var showAttendanceEditor = false
    @State private var showShortcutSheet = false
    @State private var showShortcutEditor = false
    @State private var editingShortcut: ShortcutItem?
    @State private var shortcutItems: [ShortcutItem] = [
        .init(title: "한림 SW 중심대학", url: "https://sw.hallym.ac.kr"),
        .init(title: "소프트웨어학부 공지사항", url: "https://www.hallym.ac.kr")
    ]

    @State private var scheduleItems: [ScheduleItem] = [
        .init(
            title: "AI를 활용한 적응형 수학기초",
            room: "7215",
            color: Color(hex: "F2C96D"),
            column: 1,
            startHour: 9.0,
            duration: 1.5
        ),
        .init(
            title: "AI를 활용한 적응형 수학기초",
            room: "7215",
            color: Color(hex: "F2C96D"),
            column: 3,
            startHour: 9.0,
            duration: 1.5
        ),
        .init(
            title: "HCI",
            professor: "김신정",
            room: "1125",
            color: Color(hex: "B2D57A"),
            column: 1,
            startHour: 10.5,
            duration: 1.5,
            attendanceType: .online
        ),
        .init(
            title: "HCI",
            professor: "김신정",
            room: "1125",
            color: Color(hex: "B2D57A"),
            column: 3,
            startHour: 10.5,
            duration: 1.5,
            attendanceType: .offline
        ),
        .init(
            title: "통신네트워크\n시스템",
            room: "1102",
            color: Color(hex: "F37E78"),
            column: 0,
            startHour: 13.0,
            duration: 2.0
        ),
        .init(
            title: "웹프로그래밍",
            professor: "김은주",
            room: "1226",
            color: Color(hex: "A985E8"),
            column: 0,
            startHour: 15.0,
            duration: 2.0
        ),
        .init(
            title: "통신네트워크\n시스템",
            room: "1102",
            color: Color(hex: "F37E78"),
            column: 2,
            startHour: 13.0,
            duration: 1.5
        ),
        .init(
            title: "웹프로그래밍",
            professor: "김은주",
            room: "1226",
            color: Color(hex: "A985E8"),
            column: 2,
            startHour: 15.0,
            duration: 2.0
        ),
        .init(
            title: "운영체제",
            room: "1163",
            color: Color(hex: "7BCFC4"),
            column: 4,
            startHour: 13.0,
            duration: 4.0
        ),
        .init(
            title: "오디세이세미\n나3",
            room: "1145",
            color: Color(hex: "78A9F7"),
            column: 4,
            startHour: 17.0,
            duration: 1.0
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            mainContent

            if let selectedItem {
                detailOverlay(for: selectedItem)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(5)
            }

            if showAttendanceEditor, let attendanceEditItem {
                AttendanceEditSheet(
                    items: itemsMatchingCourse(attendanceEditItem),
                    onSave: { updatedItems in
                        applyAttendanceChanges(updatedItems)
                        showAttendanceEditor = false
                        self.attendanceEditItem = nil
                    },
                    onCancel: {
                        showAttendanceEditor = false
                        self.attendanceEditItem = nil
                    }
                )
                .transition(.opacity)
                .zIndex(10)
            }

            if let directionItem {
                DirectionView(
                    item: directionItem,
                    onBack: {
                        self.directionItem = nil
                    }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .zIndex(20)
            }

            if showShortcutSheet {
                ShortcutSheet(
                    items: shortcutItems,
                    onClose: {
                        showShortcutSheet = false
                    },
                    onAdd: {
                        editingShortcut = nil
                        showShortcutSheet = false
                        showShortcutEditor = true
                    },
                    onEdit: { item in
                        editingShortcut = item
                        showShortcutSheet = false
                        showShortcutEditor = true
                    },
                    onDelete: { item in
                        shortcutItems.removeAll { $0.id == item.id }
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(30)
            }

            if showShortcutEditor {
                ShortcutEditorModal(
                    item: editingShortcut,
                    onCancel: {
                        showShortcutEditor = false
                        editingShortcut = nil
                    },
                    onSave: { savedItem in
                        if let index = shortcutItems.firstIndex(where: { $0.id == savedItem.id }) {
                            shortcutItems[index] = savedItem
                        } else {
                            shortcutItems.append(savedItem)
                        }

                        showShortcutEditor = false
                        editingShortcut = nil
                    }
                )
                .transition(.opacity)
                .zIndex(40)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedItem)
        .animation(.easeInOut(duration: 0.2), value: showAttendanceEditor)
        .animation(.easeInOut(duration: 0.22), value: directionItem)
        .animation(.easeInOut(duration: 0.2), value: showShortcutSheet)
        .animation(.easeInOut(duration: 0.2), value: showShortcutEditor)
        .toolbar(
            selectedItem == nil
            && !showAttendanceEditor
            && directionItem == nil
            && !showShortcutSheet
            && !showShortcutEditor ? .visible : .hidden,
            for: .tabBar
        )
    }

    private var mainContent: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 26)
                .padding(.top, 6)

            TimetableView(
                items: scheduleItems,
                onTapItem: { item in
                    selectedItem = item
                }
            )
            .padding(.top, 18)

            gradeCard
                .padding(.horizontal, 10)
                .padding(.top, 10)

            Spacer(minLength: 0)
        }
        .background(Color.white)
    }

    private func detailOverlay(for item: ScheduleItem) -> some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    selectedItem = nil
                }

            detailSheetContent(for: item)
                .frame(maxWidth: .infinity)
                .frame(height: 520)
                .background(Color.white)
                .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private func detailSheetContent(for item: ScheduleItem) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 9) {
                    Text(item.title.replacingOccurrences(of: "\n", with: " "))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Button {
                        attendanceEditItem = item
                        selectedItem = nil

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            showAttendanceEditor = true
                        }
                    } label: {
                        attendanceBadge(type: item.attendanceType)
                    }
                    .buttonStyle(.plain)
                }

                Text(professorText(for: item))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: "555555"))

                Text(courseDetailText(for: item))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(hex: "777777"))
                    .lineSpacing(3)
            }

            VStack(spacing: 12) {
                sheetMenuRow(icon: "bubble.left", title: "대화")
                Button {
                    directionItem = item
                    selectedItem = nil
                } label: {
                    sheetMenuRowContent(icon: "map", title: "길찾기", showsNew: true)
                }
                .buttonStyle(.plain)
                sheetMenuRow(icon: "star", title: "강의평")
                sheetMenuRow(icon: "doc.text.magnifyingglass", title: "시험 정보")
                sheetMenuRow(icon: "square.and.pencil", title: "메모 추가")
                sheetMenuRow(icon: "list.bullet", title: "할일 보기")
                sheetMenuRow(icon: "trash", title: "삭제")
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 28)
        .padding(.top, 32)
        .padding(.bottom, 16)
    }

    private func attendanceBadge(type: AttendanceType) -> some View {
        let backgroundColor: Color = type == .online
            ? Color(hex: "9E9E9E")
            : Color(hex: "E60012")

        return Text(type.rawValue)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(backgroundColor)
            )
    }

    private func sheetMenuRow(icon: String, title: String) -> some View {
        sheetMenuRowContent(icon: icon, title: title, showsNew: false)
    }

    private func sheetMenuRowContent(icon: String, title: String, showsNew: Bool) -> some View {
        HStack(spacing: 17) {
            Image(systemName: icon)
                .font(.system(size: 21))
                .frame(width: 34)
                .foregroundStyle(Color(hex: "333333"))

            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(hex: "222222"))

            Spacer()

            if showsNew {
                Text("New")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(Color(hex: "E60012"))
                    )
            }
        }
        .padding(.vertical, 5)
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 1) {
                Text("2026년 1학기")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: "9E9E9E"))

                Menu {
                    Button("2026년 1학기", action: {})
                    Button("2025년 2학기", action: {})
                    Button("2025년 1학기", action: {})
                } label: {
                    HStack(spacing: 5) {
                        Text("시간표")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(.black)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.black)
                            .padding(.top, 2)
                    }
                }
            }

            Spacer()

            HStack(spacing: 21) {
                headerButton("plus") {}
                headerButton("link") {
                    showShortcutSheet = true
                }
                headerButton("gearshape") {}
                headerButton("calendar.badge.clock") {}
            }
            .padding(.bottom, 3)
        }
    }

    private func headerButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(.black)
        }
        .buttonStyle(.plain)
    }

    private var gradeCard: some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack {
                Text("학점계산기")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black)

                Spacer()

                Button {

                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 22))
                        .foregroundStyle(Color(hex: "333333"))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 28) {
                gradeInfo(title: "평균 학점", value: "4.50", total: "/ 4.5")
                gradeInfo(title: "취득 학점", value: "114", total: "/ 130")
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 19)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color(hex: "EEEEEE"), lineWidth: 1)
        )
    }

    private func gradeInfo(title: String, value: String, total: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "444444"))

            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color(hex: "FF2D2D"))

            Text(total)
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: "9B9B9B"))
        }
    }

    private func itemsMatchingCourse(_ item: ScheduleItem) -> [ScheduleItem] {
        scheduleItems.filter {
            $0.title == item.title
            && $0.professor == item.professor
        }
        .sorted {
            if $0.column == $1.column {
                return $0.startHour < $1.startHour
            }

            return $0.column < $1.column
        }
    }

    private func applyAttendanceChanges(_ updatedItems: [ScheduleItem]) {
        for updatedItem in updatedItems {
            if let index = scheduleItems.firstIndex(where: { $0.id == updatedItem.id }) {
                scheduleItems[index].attendanceType = updatedItem.attendanceType
            }
        }
    }

    private func professorText(for item: ScheduleItem) -> String {
        item.professor.isEmpty ? "교수 정보 없음" : item.professor
    }

    private func courseDetailText(for item: ScheduleItem) -> String {
        let courseItems = itemsMatchingCourse(item)
        let schedules = courseItems
            .map { "\(dayName(for: $0.column)) \(timeRangeText(for: $0))" }
            .joined(separator: ", ")
        let rooms = uniqueTexts(courseItems.map(\.room)).joined(separator: ", ")

        if schedules.isEmpty {
            return rooms
        }

        if rooms.isEmpty {
            return schedules
        }

        return "\(schedules)\n\(rooms)"
    }

    private func uniqueTexts(_ values: [String]) -> [String] {
        values.reduce(into: [String]()) { result, value in
            guard !value.isEmpty, !result.contains(value) else { return }
            result.append(value)
        }
    }

    private func timeRangeText(for item: ScheduleItem) -> String {
        "\(timeText(item.startHour))-\(timeText(item.startHour + item.duration))"
    }

    private func timeText(_ hourValue: Double) -> String {
        let totalMinutes = Int((hourValue * 60).rounded())
        return String(format: "%d:%02d", totalMinutes / 60, totalMinutes % 60)
    }

    private func dayName(for column: Int) -> String {
        switch column {
        case 0:
            return "월"
        case 1:
            return "화"
        case 2:
            return "수"
        case 3:
            return "목"
        case 4:
            return "금"
        default:
            return ""
        }
    }
}

private struct ShortcutSheet: View {
    @Environment(\.openURL) private var openURL

    let items: [ShortcutItem]
    let onClose: () -> Void
    let onAdd: () -> Void
    let onEdit: (ShortcutItem) -> Void
    let onDelete: (ShortcutItem) -> Void

    var body: some View {
        GeometryReader { geometry in
            let sheetHeight = geometry.size.height / 3

            ZStack(alignment: .bottom) {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        onClose()
                    }

                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 9) {
                        Image(systemName: "link")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black)

                        Text("바로가기")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.black)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 26)
                    .padding(.bottom, 16)

                    List {
                        ForEach(items) { item in
                            ShortcutRow(item: item)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    openShortcut(item)
                                }
                                .listRowInsets(EdgeInsets(top: 4, leading: 24, bottom: 4, trailing: 24))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        onDelete(item)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .tint(Color(hex: "FF6B72"))

                                    Button {
                                        onEdit(item)
                                    } label: {
                                        Image(systemName: "pencil")
                                    }
                                    .tint(Color(hex: "E1E1E1"))
                                }
                            }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .contentMargins(.vertical, 0, for: .scrollContent)

                    Button(action: onAdd) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(Color(hex: "9E9E9E"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 23)
                            .background(
                                Capsule()
                                    .fill(Color(hex: "F1F1F1"))
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .padding(.bottom, 28)
                }
                .frame(maxWidth: .infinity)
                .frame(height: sheetHeight)
                .background(Color.white)
                .ignoresSafeArea(edges: .bottom)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private func openShortcut(_ item: ShortcutItem) {
        let cleanedURL = item.url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedURL.isEmpty else { return }

        let normalizedURL = cleanedURL.contains("://") ? cleanedURL : "https://\(cleanedURL)"
        guard let url = URL(string: normalizedURL) else { return }

        openURL(url)
    }
}

private struct ShortcutRow: View {
    let item: ShortcutItem

    var body: some View {
        HStack(spacing: 12) {
            ShortcutFavicon(url: item.url)
                .frame(width: 23, height: 23)

            Text(item.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(hex: "222222"))
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 15)
        .frame(height: 37)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(hex: "F3F3F3"))
        )
    }
}

private struct ShortcutEditorModal: View {
    let item: ShortcutItem?
    let onCancel: () -> Void
    let onSave: (ShortcutItem) -> Void

    @State private var title: String
    @State private var url: String

    init(
        item: ShortcutItem?,
        onCancel: @escaping () -> Void,
        onSave: @escaping (ShortcutItem) -> Void
    ) {
        self.item = item
        self.onCancel = onCancel
        self.onSave = onSave
        _title = State(initialValue: item?.title ?? "")
        _url = State(initialValue: item?.url ?? "")
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.black)

                    Text(item == nil ? "바로가기 만들기" : "바로가기 수정하기")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.black)

                    Spacer()

                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(Color(hex: "999999"))
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 11) {
                    ShortcutFavicon(url: url)
                        .frame(width: 33, height: 33)

                    TextField("북마크 제목", text: $title)
                        .font(.system(size: 12, weight: .semibold))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(.horizontal, 13)
                        .frame(height: 31)
                        .background(
                            Capsule()
                                .fill(Color(hex: "F5F5F5"))
                        )
                }

                HStack(spacing: 8) {
                    TextField("링크를 입력하시오", text: $url)
                        .font(.system(size: 11))
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()

                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "BBBBBB"))
                }
                .padding(.horizontal, 13)
                .frame(height: 31)
                .background(
                    Capsule()
                        .fill(Color(hex: "F5F5F5"))
                )

                Button {
                    let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let cleanedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
                    let saved = ShortcutItem(
                        id: item?.id ?? UUID(),
                        title: cleanedTitle.isEmpty ? "제목 없음" : cleanedTitle,
                        url: cleanedURL
                    )
                    onSave(saved)
                } label: {
                    Text("저장하기")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(Color(hex: "E60012"))
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
            .frame(width: 252)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

private struct ShortcutFavicon: View {
    let url: String

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .overlay(
                    Circle()
                        .stroke(Color(hex: "DADADA"), lineWidth: 1)
                )

            Image(systemName: iconName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(iconColor)
        }
    }

    private var iconName: String {
        url.isEmpty ? "photo" : "link"
    }

    private var iconColor: Color {
        url.isEmpty ? Color(hex: "BDBDBD") : Color(hex: "3F8CFF")
    }
}

private struct DirectionView: View {
    let item: ScheduleItem
    let onBack: () -> Void

    @State private var selectedTab = 0
    @State private var selectedFloor = 0
    @State private var imageScales: [CGFloat] = [1, 1]
    @GestureState private var imageGestureScale: CGFloat = 1
    private let tabs = ["캠퍼스맵", "구조도"]
    private let imageNames = ["Images/캠퍼스맵", "Images/구조도"]
    private let floorTabs = ["1층", "2층", "3층", "4층"]
    private let floorImageNames = ["Images/1층", "Images/2층", "Images/3층", "Images/4층"]

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 18)
                .padding(.top, 14)

            destinationChip
                .padding(.top, 16)

            tabControl
                .padding(.horizontal, 30)
                .padding(.top, 16)

            if selectedTab == 1 {
                floorControl
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
            }

            mapPager
                .padding(.top, 18)

            notice
                .padding(.horizontal, 33)
                .padding(.top, 12)
                .padding(.bottom, 12)
        }
        .background(Color.white.ignoresSafeArea())
    }

    private var topBar: some View {
        ZStack {
            Text("\(shortTitle) 강의실 길찾기")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.black)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: 210)

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(.black)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: {}) {
                    Image(systemName: "plus.square")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(.black)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 28)
    }

    private var destinationChip: some View {
        Text(roomLocationText)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(.black)
            .frame(width: 238, height: 23)
            .background(
                Capsule()
                    .fill(Color(hex: "E7E7E7"))
            )
    }

    private var tabControl: some View {
        Picker("", selection: $selectedTab) {
            ForEach(tabs.indices, id: \.self) { index in
                Text(tabs[index])
                    .tag(index)
            }
        }
        .pickerStyle(.segmented)
    }

    private var floorControl: some View {
        HStack(spacing: 8) {
            ForEach(floorTabs.indices, id: \.self) { index in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedFloor = index
                        imageScales[1] = 1
                    }
                } label: {
                    Text(floorTabs[index])
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(floorTextColor(for: index))
                        .frame(maxWidth: .infinity)
                        .frame(height: 30)
                        .background(
                            Capsule()
                                .fill(floorButtonColor(for: index))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var mapPager: some View {
        TabView(selection: $selectedTab) {
            ForEach(tabs.indices, id: \.self) { index in
                zoomableGuideImage(asset: guideAsset(for: index), index: index)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func guideAsset(for index: Int) -> GuideAsset {
        if index == 0 {
            return GuideAsset(name: imageNames[index], isAnimated: true)
        }

        if index == 1 {
            if let animatedAssetName = animatedRouteAssetName(for: selectedFloor) {
                return GuideAsset(name: animatedAssetName, isAnimated: true)
            }

            if floorImageNames.indices.contains(selectedFloor) {
                return GuideAsset(name: floorImageNames[selectedFloor], isAnimated: false)
            }
        }

        return GuideAsset(name: imageNames[index], isAnimated: false)
    }

    private func zoomableGuideImage(asset: GuideAsset, index: Int) -> some View {
        ZStack {
            Color.white

            GeometryReader { geometry in
                let imageWidth = max(geometry.size.width - 16, 0)
                let imageHeight = max(geometry.size.height - 16, 0)

                guideImageContent(asset: asset)
                    .frame(width: imageWidth, height: imageHeight)
                    .scaleEffect(effectiveImageScale(for: index))
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height / 2
                    )
            }
        }
        .clipped()
        .contentShape(Rectangle())
        .gesture(magnificationGesture(for: index))
        .onTapGesture(count: 2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                imageScales[index] = 1
            }
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = (index + 1) % tabs.count
            }
        }
        .overlay(
            Rectangle()
                .stroke(Color.black, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func guideImageContent(asset: GuideAsset) -> some View {
        if asset.isAnimated {
            AnimatedGIFView(assetName: asset.name)
        } else {
            Image(asset.name)
                .resizable()
                .scaledToFit()
        }
    }

    private func effectiveImageScale(for index: Int) -> CGFloat {
        let baseScale = imageScales.indices.contains(index) ? imageScales[index] : 1
        let gestureScale = selectedTab == index ? imageGestureScale : 1

        return clampedImageScale(baseScale * gestureScale)
    }

    private func magnificationGesture(for index: Int) -> some Gesture {
        MagnificationGesture()
            .updating($imageGestureScale) { value, state, _ in
                state = value
            }
            .onEnded { value in
                guard imageScales.indices.contains(index) else {
                    return
                }

                imageScales[index] = clampedImageScale(imageScales[index] * value)
            }
    }

    private func clampedImageScale(_ scale: CGFloat) -> CGFloat {
        min(max(scale, 1), 3)
    }

    private var notice: some View {
        HStack(spacing: 9) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "777777"))

            Text("이미지를 확대하거나 탭해서 다음 안내도를 확인하세요.")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(hex: "8A8A8A"))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 34)
        .background(
            Capsule()
                .fill(Color(hex: "E1E1E1"))
        )
    }

    private func floorTextColor(for index: Int) -> Color {
        if selectedFloor == index || highlightedFloorIndices.contains(index) {
            return .white
        }

        return Color(hex: "555555")
    }

    private func floorButtonColor(for index: Int) -> Color {
        if highlightedFloorIndices.contains(index) {
            return Color(hex: "D94A45")
        }

        if selectedFloor == index {
            return .black
        }

        return Color(hex: "E7E7E7")
    }

    private func animatedRouteAssetName(for floorIndex: Int) -> String? {
        if isHCICourse, floorIndex == 0 {
            return "Images/HCI"
        }

        if isWebProgrammingCourse {
            if floorIndex == 0 {
                return "Images/1226호1층"
            }

            if floorIndex == 1 {
                return "Images/1226호2층"
            }
        }

        return nil
    }

    private var highlightedFloorIndices: Set<Int> {
        if isHCICourse {
            return [0]
        }

        if isWebProgrammingCourse {
            return [0, 1]
        }

        return []
    }

    private var isHCICourse: Bool {
        normalizedTitle == "HCI"
    }

    private var isWebProgrammingCourse: Bool {
        normalizedTitle.contains("웹프로그래밍")
    }

    private var normalizedTitle: String {
        item.title.replacingOccurrences(of: "\n", with: " ")
    }

    private var shortTitle: String {
        normalizedTitle
            .split(separator: " ")
            .first
            .map(String.init) ?? item.title
    }

    private var roomLocationText: String {
        guard let first = item.room.first else {
            return "강의실 정보 없음"
        }

        let building = first
        let floor = item.room.dropFirst().first.map(String.init) ?? ""

        if floor.isEmpty {
            return "\(building)관 \(item.room)호"
        }

        return "\(building)관 \(floor)층 \(item.room)호"
    }
}

private struct GuideAsset {
    let name: String
    let isAnimated: Bool
}

private struct AnimatedGIFView: UIViewRepresentable {
    let assetName: String

    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        containerView.clipsToBounds = true

        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.image = animatedImage()
        imageView.startAnimating()
        imageView.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])

        return containerView
    }

    func updateUIView(_ containerView: UIView, context: Context) {
        guard let imageView = containerView.subviews.first as? UIImageView else {
            return
        }

        imageView.image = animatedImage()
        imageView.startAnimating()
    }

    private func animatedImage() -> UIImage? {
        guard
            let dataAsset = NSDataAsset(name: assetName),
            let source = CGImageSourceCreateWithData(dataAsset.data as CFData, nil)
        else {
            return UIImage(named: assetName)
        }

        let frameCount = CGImageSourceGetCount(source)
        var images: [UIImage] = []
        var duration: TimeInterval = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else {
                continue
            }

            images.append(UIImage(cgImage: cgImage))
            duration += frameDuration(at: index, source: source)
        }

        guard images.count > 1 else {
            return images.first
        }

        return UIImage.animatedImage(with: images, duration: duration)
    }

    private func frameDuration(at index: Int, source: CGImageSource) -> TimeInterval {
        let defaultDuration = 0.1
        guard
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
            let gifProperties = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any]
        else {
            return defaultDuration
        }

        let unclampedDelay = gifProperties[kCGImagePropertyGIFUnclampedDelayTime] as? TimeInterval
        let delay = unclampedDelay ?? gifProperties[kCGImagePropertyGIFDelayTime] as? TimeInterval

        return max(delay ?? defaultDuration, 0.02)
    }
}
