//
//  ConfigurePlannerViewController.swift
//  Summit
//
//  Created by Akhil Boda on 8/11/2025.
//

import UIKit

class ConfigurePlannerViewController: UIViewController {
    // MARK: - Local variables
    var creditsCompleted: Int? { FirebaseController.shared.user?.creditsCompleted ?? 0} // From firebase
    var totalDegreeCredits: Int? { FirebaseController.shared.user?.totalDegreeCredits ?? 0}
    var currentSemester: Semester? { FirebaseController.shared.user?.currentSemester ?? .summer }
    var currentYear: Int? { FirebaseController.shared.user?.currentYear ?? 0}
    var targetWam: Double? { FirebaseController.shared.user?.targetWam ?? 0}
    
    
    // MARK: - Outlets
    @IBOutlet weak var creditsCompletedTextField: UITextField!
    @IBOutlet weak var totalDegreeCreditsTextField: UITextField!
    @IBOutlet weak var expectedDegreeCompletionLabel: UILabel!
    @IBOutlet weak var currentSemesterTextField: UITextField!
    @IBOutlet weak var currentYearTextField: UITextField!
    @IBOutlet weak var targetWamTextField: UITextField!
    
    @IBOutlet weak var doneButton: UIButton!
    
    // MARK: - Actions
    
    @IBAction func doneButtonTapped(_ sender: Any) {
        // unwrap
        guard let creditsCompleted = Int(creditsCompletedTextField.text ?? "0"),
              let totalDegreeCredits = Int(totalDegreeCreditsTextField.text ?? "0"),
              let currentSemester = Semester(rawValue: currentSemesterTextField.text ?? "")?.rawValue,
              let currentYear = Int(currentYearTextField.text ?? "0"),
              let targetWam = Double(targetWamTextField.text ?? "0")
        else {
            print("Error unwrapping text fields")
            return
        }
        
        
        // perform configure in Firebase and close modal
        Task {
            do {
                try await FirebaseController.shared.configurePlanner(creditsCompleted: creditsCompleted, totalDegreeCredits: totalDegreeCredits, currentSemesterRawValue: currentSemester, currentYear: currentYear, targetWam: targetWam)
                await MainActor.run {
                    self.dismiss(animated: true)
                }
            } catch {
                print("Error configuring planner: \(error)")
                
                // present alert
                let alert = Utilities.shared.displayAlert(title: "Error", message: "Could not configure planner. Please try again later.", dismissText: "OK")
                self.present(alert, animated: true)
            }
        }
    }
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // show grabber visible
        self.sheetPresentationController?.prefersGrabberVisible = true
        
        
        // hide degree completion label
        expectedDegreeCompletionLabel.isHidden = true
        
        // preloaded details
        preloadDetails()
        
        // Do any additional setup after loading the view.
    }
    
    /*
    @objc func updateDoneButton() {
        // check that all fields are not empty
        guard !creditsCompletedTextField.text!.isEmpty, !totalDegreeCreditsTextField.text!.isEmpty, currentSemesterTextField.text!.isEmpty, currentYearTextField.text!.isEmpty, targetWamTextField.text!.isEmpty  else {
            return
        }
        
        doneButton.isEnabled = true
        
        
        /*
        // validate completed credits
        let isCreditsCompletedValidForCurrentYear = validateCreditsCompleted()
        // validate total degree credits
        let isTotalDegreeCreditsValid = validateTotalDegreeCredits()
        
        var isCreditsCompletedValid = false
        if isCreditsCompletedValidForCurrentYear {
            // check if credits comped are also less than total degree credits
            
            // unwrap text fields
            guard let creditsCompleted = Int(creditsCompletedTextField.text ?? "0"), let totalDegreeCredits = Int(totalDegreeCreditsTextField.text ?? "0") else {
                print("Error unwrapping text fields")
                return
            }
            
            isCreditsCompletedValid = creditsCompleted < totalDegreeCredits
        }
        
        if isCreditsCompletedValid && isTotalDegreeCreditsValid {
            // display expected degree completion label
            
            // get totalCredits
            let totalCredits = Int(totalDegreeCreditsTextField.text ?? "0") ?? 0
            // get creditsCompleted
            let creditsCompleted = Int(creditsCompletedTextField.text ?? "0") ?? 0
            // get currentSemester exit early if needed
            guard let currentSemester = FirebaseController.shared.user?.currentSemester else {
                print("Error getting current semester")
                return
            }
            
            // calculate expected degree completion
            let expectedDegreeCompletion = calculateCompletionDate(totalCredits: totalCredits, creditsCompleted: creditsCompleted, currentAcademicSemester: currentSemester)
            let completionSemester = "\(expectedDegreeCompletion.completionSemester)".capitalized
            let completionYear = "\(expectedDegreeCompletion.completionYear)"
            
            expectedDegreeCompletionLabel.isHidden = false
            expectedDegreeCompletionLabel.text = "\(completionSemester), \(completionYear)"
            doneButton.isEnabled = true
        } else {
            doneButton.isEnabled = false
            // hide expected completion label
            expectedDegreeCompletionLabel.isHidden = true
        }
         */
        
        
        
    }
     */
    
    // MARK: - Helpers
    
    func validateCreditsCompleted() -> Bool {
        // unwrap creditscompleted
        guard let credits = creditsCompleted else {
            return false
        }
        
        // get current year from Firebase
        guard let currentYear = FirebaseController.shared.user?.currentYear else {
            print("Unable to get user current year")
            return false
        }
        
        // ensure that units are within a range based on entered current year
        let minCredits = (currentYear - 1) * MAXCREDITSPERYEAR
        
        let maxCredits = currentYear * MAXCREDITSPERYEAR
        
        let evaluateCreditPoints = (credits >= minCredits) && (credits <= maxCredits)
        return evaluateCreditPoints
    }
    
    func validateTotalDegreeCredits() -> Bool {
        let maximumCredits = MAXCREDITSPERYEAR * MAXDEGREEDURATION
        guard let totalDegreeCreditsText = totalDegreeCreditsTextField.text, let totalDegreeCredits = Int(totalDegreeCreditsText) else {
            return false
        }
        
        // evaluate and return if total credits are valid
        return (totalDegreeCredits >= 0) && (totalDegreeCredits <= maximumCredits)
    }
    
    func preloadDetails() {
        guard let creditsCompleted = creditsCompleted,
              let totalDegreeCredits = totalDegreeCredits,
              let currentSemester = currentSemester,
              let currentYear = currentYear,
              let targetWam = targetWam else {
            return
        }
        
        creditsCompletedTextField.text = String(creditsCompleted)
        totalDegreeCreditsTextField.text = String(totalDegreeCredits)
        currentSemesterTextField.text = currentSemester.rawValue
        currentYearTextField.text = String(currentYear)
        targetWamTextField.text = String(targetWam)
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
