//
//  FirestoreUser.swift
//  Summit
//
//  Created by Akhil Boda on 4/11/2025.
//

import Firebase
import FirebaseFirestore

enum Degree: String, Codable, CaseIterable {
    
    case bachelors = "Bachelors"
    case masters = "Masters"
    case certificate = "Certificate"
    case diploma = "Diploma"
    
}

enum StudyLoad: String, Codable, CaseIterable {
    
    case partTime = "Part Time"
    case fullTime = "Full Time"
}

struct User: Codable {
    @DocumentID // firestore assigned ID
    var id: String?
    
    // first screen on user reg, required for initialisation
    // personal details
    let firstName: String
    let lastName: String
    let emailAddress: String
    
    // next two screens, optional at init
    // academic details
    var degree: Degree?
    var currentSemester: Semester?
    var currentYear: Int?
    var creditsCompleted: Int?
    var totalDegreeCredits: Int?
    var targetWam: Double?
    
    // career goals and prefs
    var careerInterests: [String]?
    var studyLoad: StudyLoad?
    
    @ServerTimestamp var createdAt: Timestamp?
    @ServerTimestamp var updatedAt: Timestamp?
    
    init (firstName : String, lastName: String, emailAddress: String, degree: Degree? = nil, currentSemester: Semester? = nil, currentYear: Int? = nil, creditsCompleted: Int? = nil, totalDegreeCredits: Int? = nil, targetWam: Double? = nil, careerInterests: [String]? = nil, studyLoad: StudyLoad? = nil) {
        self.firstName = firstName
        self.lastName = lastName
        self.emailAddress = emailAddress
        self.degree = degree
        self.currentSemester = currentSemester
        self.currentYear = currentYear
        self.creditsCompleted = creditsCompleted
        self.targetWam = targetWam
        self.careerInterests = careerInterests
        self.studyLoad = studyLoad
    }
    
    mutating func clearAcademicDetails() {
        self.degree = nil
        self.currentSemester = nil
        self.creditsCompleted = nil
        self.targetWam = nil
    }
    
    mutating func clearCareerGoals() {
        self.careerInterests = nil
        self.studyLoad = nil
    }
}
