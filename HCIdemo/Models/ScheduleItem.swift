//
//  ScheduleItem.swift
//  HCIdemo
//
//  Created by 한서연 on 5/26/26.
//

import SwiftUI

enum AttendanceType: String, CaseIterable {
    case offline = "오프라인"
    case online = "온라인"
}

struct ScheduleItem: Identifiable, Equatable {
    let id: UUID
    var title: String
    var professor: String
    var room: String
    var color: Color
    var column: Int
    var startHour: Double
    var duration: Double
    var attendanceType: AttendanceType
    var memo: String?

    init(
        id: UUID = UUID(),
        title: String,
        professor: String = "",
        room: String,
        color: Color,
        column: Int,
        startHour: Double,
        duration: Double,
        attendanceType: AttendanceType = .offline,
        memo: String? = nil
    ) {
        self.id = id
        self.title = title
        self.professor = professor
        self.room = room
        self.color = color
        self.column = column
        self.startHour = startHour
        self.duration = duration
        self.attendanceType = attendanceType
        self.memo = memo
    }
}
