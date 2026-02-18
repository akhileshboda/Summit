//
//  Utilities.swift
//  Summit
//
//  Created by Akhil Boda on 13/9/2025.
//

import Foundation
import UIKit

// placeholder for current semester and year
let CURRENTYEAR = Calendar.current.component(.year, from: Date())

// max units that can be taken in year
// monash offers 24 credits for full year units
let MAXCREDITSPERYEAR = 120
let MAXDEGREEDURATION = 6 // permit a student to complete their degree in 6 years.

// StackView Styles
let stackViewBorderWidth: CGFloat = 0.5
let stackViewCornerRadius: CGFloat = 15

class Utilities {
    // singleton use
    static let shared = Utilities()
    // Display standard alert
    func displayAlert(title: String, message: String, dismissText: String) -> UIAlertController {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: dismissText, style: .default, handler: nil))
        return alert
    }
}

func calculateCompletionDate(totalCredits: Int, creditsCompleted: Int, currentAcademicSemester: Semester) -> (completionSemester: Semester, completionYear: Int) {
    
    // MARK: - Academic Constants
    let creditsPerUnit = 6
    let unitsPerSemester = 4
    let semestersPerYear = 2
    let creditsPerSemester = unitsPerSemester * creditsPerUnit // 24 credits/semester
    let currentYear = CURRENTYEAR
    
    // 1. Calculate Time Remaining in Semesters
    let remainingCredits = totalCredits - creditsCompleted
    
    // Handle the case where the degree is already complete
    if remainingCredits <= 0 {
        return (completionSemester: currentAcademicSemester, completionYear: currentYear)
    }
    
    // Calculate total remaining semesters required (including a partial final semester)
    let fullSemesters = remainingCredits / creditsPerSemester
    let creditRemainder = remainingCredits % creditsPerSemester
    let timeRemainingSemesters = fullSemesters + (creditRemainder > 0 ? 1 : 0)
    
    // 2. Determine the Starting Semester Index
    // We assume 1 for Semester 1, and 2 for Semester 2.
    let currentSemesterIndex: Int
    switch currentAcademicSemester {
    case .s1:
        currentSemesterIndex = 1
    case .s2:
        currentSemesterIndex = 2
    // Handle any other semester types (e.g., Summer) by treating them as Semester 2 or 1 start
    default:
        currentSemesterIndex = 1
    }
    
    // 3. Project the Completion Semester Index (relative to the current year's start)
    
    // The total semester index count needed is:
    // (Total Semesters passed in current year) + (Total Semesters remaining)
    let finalSemesterIndex = (currentSemesterIndex - 1) + timeRemainingSemesters
    
    // 4. Calculate Final Year and Final Semester within that Year
    
    // Total years offset from the current year
    let yearsOffset = finalSemesterIndex / semestersPerYear
    
    // Final semester index (1 or 2) within the final year
    // Modulo 2 gives 0 or 1. We add 1 to get 1 or 2.
    // If finalSemesterIndex is 4 (a perfect 2 years), (4 % 2) is 0, giving semester 2.
    // If finalSemesterIndex is 5 (2.5 years), (5 % 2) is 1, giving semester 1.
    let projectedSemesterIndex = (finalSemesterIndex % semestersPerYear)
    
    // If projectedSemesterIndex is 0 (i.e., we finish exactly at the end of Semester 2),
    // we set it to 2 and reduce the year offset by 1.
    let finalYearOffset: Int
    let finalSemesterAsIndex: Int
    
    if projectedSemesterIndex == 0 {
        finalSemesterAsIndex = 2 // Ends exactly at Semester 2
        finalYearOffset = yearsOffset - 1 // The completion year is actually the year before the offset calculated
    } else {
        finalSemesterAsIndex = projectedSemesterIndex // Ends in Semester 1 or 2
        finalYearOffset = yearsOffset
    }
    
    // 5. Final Assembly
    let completionYear = currentYear + finalYearOffset
    let completionSemester: Semester = finalSemesterAsIndex == 1 ? .s1 : .s2
    
    return (completionSemester: completionSemester, completionYear: completionYear)
}

func validateFirstName(_ firstName: String?) -> String? {
    guard let firstName = firstName, !firstName.trimmingCharacters(in: .whitespaces).isEmpty else {
                return "First name cannot be empty."
    }
    
    if firstName.count < 2 {
        return "First name must be at least 2 characters."
    }
    if !firstName.isAlphabetic {
        return "First name should only contain letters."
    }
    return nil
}

func validateLastName(_ lastName: String?) -> String? {
    guard let lastName = lastName, !lastName.trimmingCharacters(in: .whitespaces).isEmpty else {
                return "Last name cannot be empty."
    }
    
    if lastName.count < 2 {
        return "Last name must be at least 2 characters."
    }
    if !lastName.isAlphabetic {
        return "Last name should only contain letters."
    }
    return nil
}

func validateEmail(_ email: String?) -> String? {
    guard let email = email, !email.trimmingCharacters(in: .whitespaces).isEmpty else {
               return "Email address cannot be empty."
   }
    
    let emailRegex = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
    let emailPredicate = NSPredicate(format: "SELF MATCHES[c] %@", emailRegex)
    if !emailPredicate.evaluate(with: email) {
        return "Please enter a valid email address (e.g., example@summit.com)."
    }
    
    // extra guards to avoid common bad inputs
    if email.contains("..") || email.hasPrefix(".") || email.hasSuffix(".") {
        return "Please enter a valid email address."
    }
    
    return nil
}

extension String {
    var isAlphabetic: Bool {
        let regex = "^[A-Za-z]+(?:[\\s'-][A-Za-z]+)*$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: self)
    }

    var isValidEmail: Bool {
        let regex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: self)
    }
    
}
    
