//
//  ScheduleView.swift
//  HCIdemo
//

import SwiftUI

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
            title: "통신네트워크\n시스템",
            room: "1102",
            color: Color(hex: "F37E78"),
            column: 2,
            startHour: 13.0,
            duration: 1.5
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
                gradeInfo(title: "평균 학점", value: "3.94", total: "/ 4.5")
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
    private let tabs = ["캠퍼스맵", "층별안내도", "구조도"]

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

            Spacer()
                .frame(height: 68)

            campusMap
                .padding(.horizontal, 32)

            notice
                .padding(.horizontal, 33)
                .padding(.top, 18)

            Spacer(minLength: 0)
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
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    selectedTab = index
                } label: {
                    Text(tabs[index])
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(hex: "222222"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 24)
                        .background(
                            Capsule()
                                .fill(selectedTab == index ? Color(hex: "DADADA") : Color.clear)
                                .padding(.vertical, 3)
                                .padding(.horizontal, 3)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .background(
            Capsule()
                .fill(Color(hex: "F0F0F0"))
        )
    }

    private var campusMap: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "E9F4DF"), Color(hex: "FFF7E8"), Color(hex: "E5F7F9")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            CampusMapDrawing()
                .padding(8)
        }
        .aspectRatio(1.34, contentMode: .fit)
        .overlay(
            Rectangle()
                .stroke(Color.black, lineWidth: 1)
        )
    }

    private var notice: some View {
        HStack(spacing: 9) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "777777"))

            Text("지도를 확인하면서 체크표시를 눌러 따라가보세요.")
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

    private var shortTitle: String {
        item.title
            .replacingOccurrences(of: "\n", with: " ")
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

private struct CampusMapDrawing: View {
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height

            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: width * 0.07, y: height * 0.76))
                    path.addCurve(
                        to: CGPoint(x: width * 0.94, y: height * 0.28),
                        control1: CGPoint(x: width * 0.27, y: height * 0.55),
                        control2: CGPoint(x: width * 0.61, y: height * 0.56)
                    )
                    path.move(to: CGPoint(x: width * 0.18, y: height * 0.28))
                    path.addCurve(
                        to: CGPoint(x: width * 0.82, y: height * 0.82),
                        control1: CGPoint(x: width * 0.34, y: height * 0.38),
                        control2: CGPoint(x: width * 0.59, y: height * 0.74)
                    )
                    path.move(to: CGPoint(x: width * 0.44, y: height * 0.12))
                    path.addCurve(
                        to: CGPoint(x: width * 0.50, y: height * 0.88),
                        control1: CGPoint(x: width * 0.36, y: height * 0.37),
                        control2: CGPoint(x: width * 0.60, y: height * 0.55)
                    )
                }
                .stroke(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 9, lineCap: .round))

                Group {
                    mapBuilding(x: 0.18, y: 0.48, w: 0.13, h: 0.16, color: "D56B57")
                    mapBuilding(x: 0.34, y: 0.35, w: 0.15, h: 0.12, color: "4FA7C8")
                    mapBuilding(x: 0.56, y: 0.33, w: 0.15, h: 0.14, color: "C66758")
                    mapBuilding(x: 0.72, y: 0.51, w: 0.13, h: 0.18, color: "7DB2D9")
                    mapBuilding(x: 0.43, y: 0.65, w: 0.13, h: 0.16, color: "93B866")
                    mapBuilding(x: 0.61, y: 0.70, w: 0.13, h: 0.12, color: "C58460")
                }
                .shadow(color: Color.black.opacity(0.12), radius: 2, x: 0, y: 1)

                Circle()
                    .fill(Color(hex: "D72DE6"))
                    .frame(width: 20, height: 20)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    )
                    .position(x: width * 0.20, y: height * 0.40)

                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color(hex: "EF4F4F"), lineWidth: 2)
                    .frame(width: width * 0.24, height: height * 0.17)
                    .rotationEffect(.degrees(-8))
                    .position(x: width * 0.67, y: height * 0.31)
            }
        }
    }

    private func mapBuilding(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, color: String) -> some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color(hex: color))
                .frame(width: geometry.size.width * w, height: geometry.size.height * h)
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.35))
                        .frame(height: 6),
                    alignment: .top
                )
                .position(x: geometry.size.width * x, y: geometry.size.height * y)
        }
    }
}
