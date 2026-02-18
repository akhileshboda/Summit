//
//  UnitValidator.swift
//  Summit
//
//  Created by Akhil Boda on 18/10/2025.
//

// MARK: - Validation Helper
import Foundation

struct UnitValidator {
    // Checks if user has entered a valid unit code
    static func isValidUnitCode(_ code: String?) -> Bool {
        guard let code = code?.trimmingCharacters(in: .whitespacesAndNewlines),
              !code.isEmpty else { return false }
        // Must start with letters and end with digits (e.g. FIT3178)
        let regex = try! NSRegularExpression(pattern: "^[A-Z]{3,4}[0-9]{4}$")
        return regex.firstMatch(in: code.uppercased(), options: [], range: NSRange(location: 0, length: code.count)) != nil
    }
    
    // Non-empty, minimum length, and only reasonable characters for a name
       static func isValidUnitName(_ text: String?) -> Bool {
           let name = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
           guard name.count >= 3 else { return false }
           // Allow letters, numbers, spaces, and common punctuation (hyphen/slash/ampersand etc.)
           return name.range(of: #"^[A-Za-z0-9 .,'&()/\-]+$"#, options: .regularExpression) != nil
       }
    
    // Checks if user has entered a suitable value to represent credit points
    static func isValidCreditPoints(_ text: String?) -> Bool {
        guard let text = text, let value = Int(text) else { return false }
        return value >= 3 && value <= 12
    }
}
