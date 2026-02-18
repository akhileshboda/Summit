//
//  Unit.swift
//  Summit
//
//  Created by Akhil Boda on 19/10/2025.
//

import Foundation
import FirebaseFirestore

// Enum helps support ordering for Transcript
enum Semester: String, Codable, CaseIterable {
    case summer = "Summer"
    case s1     = "Semester 1"
    case winter = "Winter"
    case s2     = "Semester 2"

    var order: Int {
        switch self { case .summer: return 0; case .s1: return 1; case .winter: return 2; case .s2: return 3 }
    }
}

enum Grade: String, CaseIterable {
    case fail = "F"
    case pass = "P"
    case credit = "C"
    case distinction = "D"
    case highDistinction = "HD"
    case withdrawnNoFail = "WNF"
    case withdrawnFail = "WF"
    
    static func from(mark: Int) -> Grade {
        switch mark {
        case 80...100: return .highDistinction
        case 70..<80:  return .distinction
        case 60..<70:  return .credit
        case 50..<60:  return .pass
        default:       return .fail
        }
    }
}

// used within project
struct Unit: Codable {
    // Firestore document ID (populated by Firestore). Must be an optional stored property.
    @DocumentID var docID: String?
    let unitCode: String
    let unitName: String
    let creditPoints: Int
    let year: Int
    let semester: Semester   // "Summer","Semester 1","Semester 2","Winter"
    let status: String     // "Planned","Enrolled","Completed",...
    let mark: String?     // optional
    let notes: String?
    
    @ServerTimestamp var createdAt: Timestamp?
    @ServerTimestamp var updatedAt: Timestamp?

    // Derived key computed when new unit is added to Firestore
    var derivedDocID: String {
        let key = "\(unitCode.uppercased())_\(year)_\(semester.rawValue.uppercased())"
        return key.replacingOccurrences(of: " ", with: "_")
    }
}
