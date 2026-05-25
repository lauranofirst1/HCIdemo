//
//  TimetableView.swift
//  HCIdemo
//

import SwiftUI
import UIKit

struct TimetableView: View {
    let items: [ScheduleItem]
    let onTapItem: (ScheduleItem) -> Void

    private let days = ["월", "화", "수", "목", "금"]

    var body: some View {
        GeometryReader { geo in
            let timeWidth: CGFloat = 30
            let headerHeight: CGFloat = 20
            let startHour: Double = 9
            let endHour: Double = 18
            let hourCount = Int(endHour - startHour)
            let rowHeight = (geo.size.height - headerHeight) / CGFloat(hourCount)
            let columnWidth = (geo.size.width - timeWidth) / CGFloat(days.count)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white)

                dayHeader(
                    timeWidth: timeWidth,
                    columnWidth: columnWidth,
                    headerHeight: headerHeight
                )

                horizontalLines(
                    headerHeight: headerHeight,
                    rowHeight: rowHeight,
                    hourCount: hourCount
                )

                verticalLines(
                    timeWidth: timeWidth,
                    columnWidth: columnWidth
                )

                timeLabels(
                    headerHeight: headerHeight,
                    rowHeight: rowHeight,
                    startHour: Int(startHour),
                    endHour: Int(endHour)
                )

                ForEach(items) { item in
                    scheduleBlock(
                        item: item,
                        timeWidth: timeWidth,
                        headerHeight: headerHeight,
                        columnWidth: columnWidth,
                        rowHeight: rowHeight,
                        startHour: startHour
                    )
                    .onTapGesture {
                        onTapItem(item)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color(UIColor.systemGray5), lineWidth: 1)
            )
        }
        .frame(height: 468)
        .padding(.horizontal, 10)
    }

    private func dayHeader(
        timeWidth: CGFloat,
        columnWidth: CGFloat,
        headerHeight: CGFloat
    ) -> some View {
        HStack(spacing: 0) {
            Color.clear
                .frame(width: timeWidth, height: headerHeight)

            ForEach(days, id: \.self) { day in
                Text(day)
                    .font(.system(size: 10))
                    .foregroundStyle(Color(UIColor.systemGray))
                    .frame(width: columnWidth, height: headerHeight)
            }
        }
    }

    private func horizontalLines(
        headerHeight: CGFloat,
        rowHeight: CGFloat,
        hourCount: Int
    ) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(0...hourCount, id: \.self) { index in
                Rectangle()
                    .fill(Color(UIColor.systemGray5))
                    .frame(height: 0.7)
                    .offset(
                        x: 0,
                        y: headerHeight + CGFloat(index) * rowHeight
                    )
            }
        }
    }

    private func verticalLines(
        timeWidth: CGFloat,
        columnWidth: CGFloat
    ) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(0...days.count, id: \.self) { index in
                Rectangle()
                    .fill(Color(UIColor.systemGray5))
                    .frame(width: 0.7)
                    .offset(
                        x: timeWidth + CGFloat(index) * columnWidth,
                        y: 0
                    )
            }
        }
    }

    private func timeLabels(
        headerHeight: CGFloat,
        rowHeight: CGFloat,
        startHour: Int,
        endHour: Int
    ) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(startHour..<endHour, id: \.self) { hour in
                Text("\(hour)")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(UIColor.systemGray))
                    .frame(width: 24, alignment: .trailing)
                    .offset(
                        x: 0,
                        y: headerHeight + CGFloat(hour - startHour) * rowHeight - 2
                    )
            }
        }
    }

    private func scheduleBlock(
        item: ScheduleItem,
        timeWidth: CGFloat,
        headerHeight: CGFloat,
        columnWidth: CGFloat,
        rowHeight: CGFloat,
        startHour: Double
    ) -> some View {
        let blockX = timeWidth + CGFloat(item.column) * columnWidth
        let blockY = headerHeight + CGFloat(item.startHour - startHour) * rowHeight
        let blockHeight = CGFloat(item.duration) * rowHeight

        return scheduleBlockContent(item: item)
            .frame(
                width: columnWidth,
                height: blockHeight,
                alignment: .topLeading
            )
            .background(item.attendanceType == .online ? item.color.opacity(0.72) : item.color)
            .offset(x: blockX, y: blockY)
    }

    private func scheduleBlockContent(item: ScheduleItem) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .truncationMode(.tail)
                .multilineTextAlignment(.leading)

            Text(item.room)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.95))

            if item.attendanceType == .online {
                Text("+ online")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white.opacity(0.95))
                    .padding(.top, 3)
            }
        }
        .padding(.leading, 4)
        .padding(.top, 4)
    }
}
