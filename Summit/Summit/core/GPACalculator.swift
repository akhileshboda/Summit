//
//  GPACalculator.swift
//  Summit
//
//  Created by Akhil Boda on 7/11/2025.
//

func calculateGPA(for units: [Unit]) -> String {
    
    let gradedUnits = units.filter {
        $0.status.lowercased() == "completed" && Int($0.mark ?? "") != nil
    }

    guard !gradedUnits.isEmpty else { return "" }

    var totalWeightedPoints = 0.0
    var totalCreditPoints = 0.0

    for unit in gradedUnits {
        guard let markStr = unit.mark, let mark = Int(markStr) else { continue }

        let grade = Grade.from(mark: mark)
        let gpaValue: Double
        switch grade {
        case .highDistinction: gpaValue = 4.0
        case .distinction:     gpaValue = 3.0
        case .credit:          gpaValue = 2.0
        case .pass:            gpaValue = 1.0
        default:               gpaValue = 0.0
        }

        totalWeightedPoints += gpaValue * Double(unit.creditPoints)
        totalCreditPoints   += Double(unit.creditPoints)
    }

    guard totalCreditPoints > 0 else { return ""}

    let gpa = totalWeightedPoints / totalCreditPoints
    return String(format: "%.2f", (gpa * 100).rounded() / 100)
    
}

/// Calculates the Weighted Average Mark (WAM) on a 100-point scale.
/// WAM = Sum of (Mark * CreditPoints) / Sum of (CreditPoints)
/// - Parameter units: An array of `Unit` objects to be included in the calculation.
/// - Returns: A String representing the WAM, formatted to two decimal places, or "" if no valid units are found.
func calculateWAM(for units: [Unit]) -> String {
    
    // 1. Filter for completed units that have a valid integer mark.
    let gradedUnits = units.filter {
        $0.status.lowercased() == "completed" && Int($0.mark ?? "") != nil
    }

    // 2. If no units are valid for WAM, return an empty string.
    guard !gradedUnits.isEmpty else { return "" }

    var totalWeightedMark = 0.0
    var totalCreditPoints = 0.0

    // 3. Loop through each valid unit to sum marks and credits.
    for unit in gradedUnits {
        // We can safely unwrap mark because the filter step already validated it.
        guard let markStr = unit.mark, let mark = Int(markStr) else { continue }

        // WAM calculation uses the actual mark (0-100), weighted by credit points.
        totalWeightedMark += Double(mark) * Double(unit.creditPoints)
        totalCreditPoints += Double(unit.creditPoints)
    }

    // 4. Guard against division by zero.
    guard totalCreditPoints > 0 else { return "" }

    // 5. Calculate the final WAM.
    let wam = totalWeightedMark / totalCreditPoints

    // 6. Format to 1dp and return as a String.
    // The rounding logic from your GPA function is applied here too.
    return String(format: "%.1f", (wam * 100).rounded() / 100)
}

/// Calculates the WAM point difference between the two most recently completed semesters.
/// - Parameter units: A complete array of all the user's `Unit` objects.
/// - Returns: A formatted string representing the difference (e.g., "+1.2", "-0.5"), or "" if a comparison isn't possible.
func calculateWamDifference(for units: [Unit]) -> String {
    // 1. Completed units with numeric marks
    let gradedUnits = units.filter {
        $0.status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "completed"
        && Int($0.mark ?? "") != nil
    }

    // 2. Group by (year, semesterOrder), only S1/S2 if that's your intent
    struct SemKey: Hashable {
        let year: Int
        let order: Int
    }

    var unitsBySemester: [SemKey: [Unit]] = [:]

    for unit in gradedUnits {
        // Map your Semester enum to an order
        let order: Int
        switch unit.semester {
        case .s1:    order = 1
        case .s2:    order = 2
        default:
            // skip Summer/Winter if you don't want them in the comparison
            continue
        }

        let key = SemKey(year: unit.year, order: order)
        unitsBySemester[key, default: []].append(unit)
    }

    // Need at least two distinct completed semesters
    guard unitsBySemester.keys.count >= 2 else { return "" }

    // 3. Helper: WAM for one semester (Double)
    func wam(for semesterUnits: [Unit]) -> Double? {
        var totalWeighted = 0.0
        var totalCP = 0.0

        for u in semesterUnits {
            guard
                let markStr = u.mark,
                let mark = Int(markStr)
            else { continue }

            totalWeighted += Double(mark) * Double(u.creditPoints)
            totalCP += Double(u.creditPoints)
        }

        guard totalCP > 0 else { return nil }
        return totalWeighted / totalCP
    }

    // 4. Sort keys by recency: year desc, then semester order desc
    let sortedKeys = unitsBySemester.keys.sorted {
        if $0.year != $1.year { return $0.year > $1.year }
        return $0.order > $1.order
    }

    let mostRecentKey = sortedKeys[0]
    let previousKey   = sortedKeys[1]

    guard
        let currentWAM = wam(for: unitsBySemester[mostRecentKey] ?? []),
        let previousWAM = wam(for: unitsBySemester[previousKey] ?? [])
    else {
        return ""
    }

    let diff = currentWAM - previousWAM
    return String(format: "%+.1f", diff)
    
    /*
    // 1. Filter for units that are "completed" and have a valid integer mark.
    let gradedUnits = units.filter {
        $0.status.lowercased() == "completed" && Int($0.mark ?? "") != nil
    }
    
    // 2. Group these units by their academic period (Year + Semester).
    // We create a "SortableSemesterKey" (e.g., Year 3, S1 -> 31) to find the most recent ones.
    typealias SortableSemesterKey = Int
    var unitsBySemester = [SortableSemesterKey: [Unit]]()

    for unit in gradedUnits {
        // Creates a sortable key. e.g., Year 3, Semester 1 (order: 1) becomes 31.
        let key: SortableSemesterKey = (unit.year * 10) + unit.semester.order
        unitsBySemester[key, default: []].append(unit)
    }

    // 3. We must have at least two distinct, completed semesters to make a comparison.
    guard unitsBySemester.keys.count >= 2 else {
        return "" // Not enough data to compare
    }

    // 4. Calculate the WAM for each individual semester.
    var wamBySemester = [SortableSemesterKey: Double]()
    for (key, semesterUnits) in unitsBySemester {
        // Re-use the calculateWAM function for each semester's units.
        let wamString = calculateWAM(for: semesterUnits)
        if let wamDouble = Double(wamString) {
            wamBySemester[key] = wamDouble
        }
    }
    
    // 5. Get the keys (e.g., 31, 30, 23, 21...) and sort them from most recent to oldest.
    let sortedKeys = wamBySemester.keys.sorted(by: >) // Descending order

    let mostRecentKey = sortedKeys[0] // e.g., 31
    let previousKey = sortedKeys[1]   // e.g., 30

    // 6. Get the WAM for the two most recent semesters.
    guard let currentWAM = wamBySemester[mostRecentKey],
          let previousWAM = wamBySemester[previousKey] else {
        return "" // Should not happen, but a good safeguard.
    }

    // 7. Calculate the difference.
    let difference = currentWAM - previousWAM

    // 8. Format the string to one decimal place, always showing the sign (e.g., "+1.2").
    return String(format: "%+.1f", difference)
     */
    
    
}
