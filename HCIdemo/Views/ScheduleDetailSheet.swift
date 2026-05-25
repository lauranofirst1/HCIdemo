//
//  Untitled.swift
//  HCIdemo
//
//  Created by 한서연 on 5/26/26.
//

import SwiftUI
import UIKit

struct ScheduleDetailSheet: View {
    let item: ScheduleItem
    let onTapAttendance: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(Color(hex: "DADADA"))
                .frame(width: 40, height: 5)
                .padding(.top, 10)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        Text(item.title.replacingOccurrences(of: "\n", with: ""))
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.black)

                        Button(action: onTapAttendance) {
                            Text(item.attendanceType.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule()
                                        .fill(Color(hex: "3B71FF"))
                                )
                        }
                        .buttonStyle(.plain)
                    }

                    Text(item.professor.isEmpty ? "김신정" : item.professor)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(Color(hex: "555555"))

                    HStack(spacing: 8) {
                        Text("화 10:30-12:00, 목 10:30-12:00")
                            .font(.system(size: 12))
                        Circle()
                            .fill(Color(hex: "DADADA"))
                            .frame(width: 4, height: 4)
                        Text(item.room)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color(hex: "666666"))
                }

                Spacer()

                Button(action: {}) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "666666"))
                        .frame(width: 38, height: 38)
                        .background(Color(hex: "F7F7F8"))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 14) {
                sheetMenuRow(icon: "bubble.left", title: "대화")
                sheetMenuRow(icon: "star", title: "강의평")
                sheetMenuRow(icon: "doc.text.magnifyingglass", title: "시험 정보")
                sheetMenuRow(icon: "square.and.pencil", title: "메모 추가")
                sheetMenuRow(icon: "list.bullet", title: "할일 보기")
                sheetMenuRow(icon: "trash", title: "삭제")
            }
            .padding(.top, 10)

            Spacer(minLength: 0)
        }
        .padding(.top, 10)
        .padding(.horizontal, 24)
        .padding(.bottom, 30)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(30, corners: [.topLeft, .topRight])
        .ignoresSafeArea(edges: .all)
    }

    private func sheetMenuRow(icon: String, title: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .frame(width: 20)
                .foregroundStyle(Color(hex: "333333"))

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(hex: "222222"))

            Spacer()
        }
        .padding(.vertical, 12)
    }
}

fileprivate struct RoundedCorner: Shape {
    var radius: CGFloat = 0
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

fileprivate extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}
