import SwiftUI

struct AttendanceEditSheet: View {
    @State private var editableItems: [ScheduleItem]

    let onSave: ([ScheduleItem]) -> Void
    let onCancel: () -> Void

    init(
        items: [ScheduleItem],
        onSave: @escaping ([ScheduleItem]) -> Void,
        onCancel: @escaping () -> Void
    ) {
        _editableItems = State(initialValue: items)
        self.onSave = onSave
        self.onCancel = onCancel
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(courseTitle)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.black)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Text(professorName)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: "555555"))
                    }

                    Spacer()

                    Button {
                        onCancel()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17))
                            .foregroundStyle(Color(hex: "999999"))
                    }
                    .buttonStyle(.plain)
                }

                VStack(spacing: 14) {
                    ForEach(editableItems.indices, id: \.self) { index in
                        attendanceRow(index: index)
                    }
                }

                Button {
                    onSave(editableItems)
                } label: {
                    Text("저장하기")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color(hex: "E60012"))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 22)
            .frame(width: 285)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var courseTitle: String {
        editableItems.first?.title.replacingOccurrences(of: "\n", with: " ") ?? ""
    }

    private var professorName: String {
        editableItems.first?.professor.isEmpty == false
            ? editableItems.first?.professor ?? ""
            : "교수 정보 없음"
    }

    private func attendanceRow(index: Int) -> some View {
        let item = editableItems[index]
        let dayText = dayName(for: item.column)
        let timeText = "\(dayText) \(timeRangeText(for: item))"

        return HStack(spacing: 7) {
            VStack(alignment: .leading, spacing: 2) {
                Text(timeText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.black)

                Text(item.room)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(hex: "777777"))
            }

            Spacer()

            Text("온라인")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "777777"))

            Button {
                editableItems[index].attendanceType = .online
            } label: {
                Image(systemName: editableItems[index].attendanceType == .online ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18))
                    .foregroundStyle(
                        editableItems[index].attendanceType == .online
                        ? Color(hex: "E60012")
                        : Color(hex: "BBBBBB")
                    )
            }
            .buttonStyle(.plain)

            Text("오프라인")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "777777"))

            Button {
                editableItems[index].attendanceType = .offline
            } label: {
                Image(systemName: editableItems[index].attendanceType == .offline ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18))
                    .foregroundStyle(
                        editableItems[index].attendanceType == .offline
                        ? Color(hex: "E60012")
                        : Color(hex: "BBBBBB")
                    )
            }
            .buttonStyle(.plain)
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
