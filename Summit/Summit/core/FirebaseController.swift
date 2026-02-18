import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore
import FirebaseAI

enum AuthError: Error {
    case emailAlreadyInUse
    case userNotFound
}

protocol AuthenticationListener: AnyObject {
    func onAuthStateChanged(user: FirebaseAuth.User?)
}

class FirebaseController {
    static let shared = FirebaseController()
    
    var authController: Auth
    var database: Firestore
    var ai: FirebaseAI
    var authHandle: AuthStateDidChangeListenerHandle?
    var authUser: FirebaseAuth.User? { authController.currentUser }
    var uid: String { authUser?.uid ?? "" } // if cached authUser is found, assigns a meaningful literal otherwise ""
    var user: User?
    weak var unitListener: UnitListener? // use weak to avoid retain cycles
    var unitsSnapshotRegistration: ListenerRegistration? // FirebaseSDK for registering as a listner to live changes in Firebase/Firestore
    
    private init() {
        self.authController = Auth.auth()
        self.database = Firestore.firestore()
        self.ai = FirebaseAI.firebaseAI()
    }
    
    // Start/stop global auth listener
    func startAuthListener(listener: AuthenticationListener) {
        stopAuthListener()
        authHandle = authController.addStateDidChangeListener { _, user in
            listener.onAuthStateChanged(user: user)
        }
    }
    
    func stopAuthListener() {
        if let handle = authHandle { authController.removeStateDidChangeListener(handle) }
        authHandle = nil
    }
    
    // Register with async/await - throws errors
    func register(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await authController.createUser(withEmail: email, password: password)
        
        let userData: [String: Any] = [
            "uid": self.uid,
            "email": email.lowercased(),
            "role": "user",
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        try await database.collection("users").document(uid).setData(userData, merge: true)
        
        return result.user
    }
    
    func saveUser(user: User, for uid: String) async throws {
        // get docref using uid
        let ref = self.database.collection("users").document(uid)
        
        try ref.setData(from: user, merge: false)
    }
    
    // get user using current logged in user uid
    func setUser() async throws {
        
        // query snapshot
        let snapshot = try await self.database.collection("users").document(uid).getDocument()
        
        // map snapshot to User else throw an error if unsuccesful, handled by caller
        user = try snapshot.data(as: User.self)
    }
    
    func getCurrentSemeser() -> Semester? {
        return user?.currentSemester
    }
    
    func updateCareerInterests(with interests: [String]) async throws {
        // get user doc ref
        let docRef = database.collection("users").document(uid)
        
        let updatedCareerInterests = ["careerInterests": interests]
        
        // perform update and throw any errors
        try await docRef.updateData(updatedCareerInterests)
    }
    
    // Sign in with async/await - throws errors
    func signIn(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await authController.signIn(withEmail: email, password: password)
        return result.user
    }

    // UPDATED: Sign out - throws errors
    func signOut() throws {
        try authController.signOut()
    }
    
}

/// FIRESTORE UNITS


// VC's subscribe to listent to any live changes
protocol UnitListener: AnyObject {
    func onUnitsChanged(_ units: [Unit])
}


// Track success state of unit upload to Firestore
enum UnitResult: String, Error {
    case alreadyExists = "Unit already exists"
    case uploadSuccess = "Upload successful"
    case notFound = "Unit not found"
    case failedDelete = "Failed to delete unit"
}

extension FirebaseController {
    // Method to add a new unit to Firestore
    func addUnit(uid: String, unit: Unit) async throws -> UnitResult {
        let ref = database.collection("users").document(uid)
            .collection("units").document(unit.derivedDocID)
        
        // Check if a unit already exists - prevent overwriting
        let snapshot = try await ref.getDocument()
        guard !snapshot.exists else { // if a snapshot exists returns true, therefore becomes false and fails guard, throws error
            throw UnitResult.alreadyExists
        }
        
        var payload = unit
        payload.createdAt = nil
        payload.updatedAt = nil
        
        try ref.setData(from: payload, merge: false)
        
        // return unit was successfully uploaded
        return UnitResult.uploadSuccess
    }
    
    // Method to retrieve an existing unit from Firestore with a docID
    func getUnit(uid: String, docID: String) async throws -> Unit {
            let ref = database.collection("users").document(uid)
                .collection("units").document(docID)
            
            let snapshot = try await ref.getDocument()
            
            guard snapshot.exists else {
                throw UnitResult.notFound
            }
            
            // Return the unit
            return try snapshot.data(as: Unit.self)
        }
    
    // Method to retrieve multiple units for a user given a semester and year
    func getUnits(semester: String, year: Int) async throws -> [Unit] {
        // try to retrieve snapshot of documents from Firestore
        let snapshot = try await database
            .collection("users").document(uid)
            .collection("units")
            .whereField("semester", isEqualTo: semester)
            .whereField("year", isEqualTo: year)
            .getDocuments()
        
        // Throw error if query snapshot is empty, guard fails if snapshot is empty
        guard !snapshot.isEmpty else {
            throw UnitResult.notFound
        }
        
        // return populated query snapshot
        return try snapshot.documents.compactMap { doc in
            try doc.data(as: Unit.self)
        }
    }
    
    // Retrieve all units for a user
    func getAllUnits() async throws -> [Unit] {
        
        let snapshot = try await database.collection("users")
                .document(uid)
                .collection("units")
                .getDocuments()
            
        return try snapshot.documents.compactMap { doc in
            try doc.data(as: Unit.self)
        }
    }
    
    // Method to perform deletion of a unit in Firestore
    func deleteUnit(unitID: String) async throws {
        guard let uid = FirebaseController.shared.authUser?.uid else {
            print("Error getting uid from FirebaseController")
            return
        }
        
        // get docRef
        let docRef = FirebaseController.shared.database
            .collection("users")
            .document(uid)
            .collection("units")
            .document(unitID)
        
        // perform deletion
        try await docRef.delete()
    }
    
    // update completed credits and total credits to Firebase user doc
    func configurePlanner(creditsCompleted: Int, totalDegreeCredits: Int, currentSemesterRawValue: String, currentYear: Int, targetWam: Double) async throws {
        // get user doc ref
        let docRef = database.collection("users").document(uid)
        
        // create update payload dictionary
        let payload: [String: Any] = [
            "creditsCompleted": creditsCompleted,
            "totalDegreeCredits": totalDegreeCredits,
            "currentSemester": currentSemesterRawValue,
            "currentYear": currentYear,
            "targetWam": targetWam
        ]
        
        // perform update and throw any errors
        try await docRef.updateData(payload)
    }
    
    func setUnitCompleted(unitId: String, mark: Int) async throws {
        let docRef = database.collection("users").document(uid).collection("units").document(unitId)
        let payload: [String: String] = [
            "status": "Completed",
            "mark": String(mark)
        ]
        
        try await docRef.updateData(payload)
    }
    
    // MARK: - Unit Listeners
    func startUnitsListener( listener: UnitListener) {
        // Clean up any existing listener
        unitsSnapshotRegistration?.remove()
        unitsSnapshotRegistration = nil

        // Register new delegate
        self.unitListener = listener

        // Attach Firestore snapshot listener
        unitsSnapshotRegistration = database
            .collection("users")
            .document(self.uid)
            .collection("units")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self else { return }
                if let error = error {
                    print("Units listener error: \(error)")
                    return
                }
                guard let docs = snapshot?.documents else { return }

                let units: [Unit] = docs.compactMap { doc in
                    try? doc.data(as: Unit.self)
                }

                self.unitListener?.onUnitsChanged(units)
            }
    }
    
    func stopUnitsListener() {
        unitsSnapshotRegistration?.remove()
        unitsSnapshotRegistration = nil
        unitListener = nil
    }
}


