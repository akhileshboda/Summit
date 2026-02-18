//
//  PlannerViewController.swift
//  Summit
//
//  Created by Akhil Boda on 14/9/2025.
//

/**
 TO DO:
 - update study load label
 - up to five units at one time? (typical max full time load)
 */

import UIKit

class PlannerViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    
    // MARK: - Local variables
    var currentUnits: [Unit]?
    
    
    // MARK: - Outlets
    @IBOutlet weak var plannerStackView: UIStackView!
    @IBOutlet weak var plannerTableView: UITableView!
    @IBOutlet weak var studyLoadLabel: UILabel!
    @IBOutlet weak var studyLoadStackView: UIStackView!
    @IBOutlet weak var placeholderLabel: UILabel!
    @IBOutlet weak var semesterLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    @IBOutlet weak var expectedCompletionLabel: UILabel!
    @IBOutlet weak var expectedCompletionStackView: UIStackView!
    @IBOutlet weak var configureButton: UIButton!
    
    
    // credit progress
    @IBOutlet weak var creditProgressLabel: UILabel!
    @IBOutlet weak var creditProgressProgressView: UIProgressView!
    @IBOutlet weak var remainingCreditsLabel: UILabel!
    
    
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        plannerTableView.delegate = self
        plannerTableView.dataSource = self
        
        // Set stack views styling
        plannerStackView.layer.cornerRadius = stackViewCornerRadius
        studyLoadLabel.text = "Full-Time"
        studyLoadStackView.layer.cornerRadius = stackViewCornerRadius
        
        // set button styles
        configureButton.layer.borderColor = UIColor.opaqueSeparator.cgColor
        configureButton.layer.borderWidth = 0.5
        configureButton.layer.cornerRadius = 8
        
        

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // placeholder label default on
        if currentUnits != nil {
            placeholderLabel.isHidden = false
            plannerTableView.isHidden = true
        }
        
        // Start the process of loading user data and units
        loadData()
        
        // set credit progress details
        setCreditProgress()
        
        
    }
    
    
    
    // MARK: - Delegate methods
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return currentUnits?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // safely unwrap current units before attempting populate table rows
        guard currentUnits != nil else { return UITableViewCell()}
        
        // Proceed if currentUnits is populated
        let cell = tableView.dequeueReusableCell(withIdentifier: "PlannerTableViewCell", for: indexPath) as! PlannerTableViewCell
        
        cell.unitCodeLabel.text = currentUnits![indexPath.row].unitCode
        cell.unitNameLabel.text = currentUnits![indexPath.row].unitName
        cell.semesterLabel.text = currentUnits![indexPath.row].semester.rawValue
        cell.yearLabel.text = String(currentUnits![indexPath.row].year)
        cell.creditPointsLabel.text = String(currentUnits![indexPath.row].creditPoints) + " CP"
        cell.statusLabel.text = currentUnits![indexPath.row].status
        
        return cell
    }
    
    func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        // Allow deletions only
        guard editingStyle == .delete else { return }
        
        // get unit
        let currentUnit = currentUnits![indexPath.row]
        let unitName = currentUnit.unitName
        
        // display alert confirmation message to user
        let alert = UIAlertController(title: "Confirm Deletion", message: "Are you sure you want to delete:\n\(unitName)\n\nIt will also be deleted from your transcript and cannot be undone.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "No, Cancel", style: .default, handler: nil))
        alert.addAction(UIAlertAction(title: "Yes, Delete", style: .destructive) { _ in
            // completion handler performs deletion in Firestore
            // get unit id
            let unitID = self.currentUnits![indexPath.row].derivedDocID
            
            // Perform deletion in Firestore
            Task {
                    do {
                        // Try deleting the unit from Firestore asynchronously
                        try await FirebaseController.shared.deleteUnit(unitID: unitID)
                        
                        // Once deletion succeeds, update the local data and UI on the main thread
                        await MainActor.run {
                            // Remove the unit from local data source
                            self.currentUnits?.remove(at: indexPath.row)
                            
                            // Animate the row removal
                            tableView.deleteRows(at: [indexPath], with: .automatic)
                            
                            // Optionally update related UI, e.g., study load, placeholder visibility
                            if self.currentUnits?.isEmpty ?? true {
                                self.placeholderLabel.isHidden = false
                                self.plannerTableView.isHidden = true
                            }
                        }
                    } catch {
                        // Handle Firestore deletion error: log it or show alert
                        print("Error deleting unit from Firestore: \(error)")
                    }
            
            }
            
            // Display popover animation on successful deletion
            
        })
        present(alert, animated: false)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let completeAction = UIContextualAction(style: .normal, title: "Complete Unit") {_,_,_ in
            
            let alert = UIAlertController(title: "Complete Unit", message: "Are you sure you want to mark this unit as complete?", preferredStyle: .alert)
            
            alert.addTextField() {
                $0.placeholder = "Enter mark"
                $0.keyboardType = .numberPad
            }
            
            alert.addAction(UIAlertAction(title: "No, Cancel", style: .default, handler: nil))
            alert.addAction(UIAlertAction(title: "Yes, Complete", style: .default, handler: { (_) in
                let currentUnit = self.currentUnits![indexPath.row]
                let unitId = currentUnit.derivedDocID
                
                let textField = alert.textFields?.first
                let mark = Int(textField?.text ?? "") ?? -1
                
                if mark >= 0 && mark <= 100 {
                    // perform completion async to Firestore
                    Task {
                        do {
                            try await FirebaseController.shared.setUnitCompleted(unitId: unitId, mark: mark)
                            await MainActor.run {
                                self.plannerTableView.reloadData()
                            }
                        } catch {
                            print("Error completing unit: \(error)")
                        }
                    }
                }
            }))
            
            self.present(alert, animated: false)
        }
        
        completeAction.backgroundColor = .accent
        completeAction.image = UIImage(systemName: "checkmark")
        
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") {_,_,_ in
            // get unit
            let currentUnit = self.currentUnits![indexPath.row]
            let unitName = currentUnit.unitName
            
            // display alert confirmation message to user
            let alert = UIAlertController(title: "Confirm Deletion", message: "Are you sure you want to delete:\n\(unitName)\n\nIt will also be deleted from your transcript and cannot be undone.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "No, Cancel", style: .default, handler: nil))
            alert.addAction(UIAlertAction(title: "Yes, Delete", style: .destructive) { _ in
                // completion handler performs deletion in Firestore
                // get unit id
                let unitID = self.currentUnits![indexPath.row].derivedDocID
                
                // Perform deletion in Firestore
                Task {
                        do {
                            // Try deleting the unit from Firestore asynchronously
                            try await FirebaseController.shared.deleteUnit(unitID: unitID)
                            
                            // Once deletion succeeds, update the local data and UI on the main thread
                            await MainActor.run {
                                // Remove the unit from local data source
                                self.currentUnits?.remove(at: indexPath.row)
                                
                                // Animate the row removal
                                tableView.deleteRows(at: [indexPath], with: .automatic)
                                
                                // Optionally update related UI, e.g., study load, placeholder visibility
                                if self.currentUnits?.isEmpty ?? true {
                                    self.placeholderLabel.isHidden = false
                                    self.plannerTableView.isHidden = true
                                }
                            }
                        } catch {
                            // Handle Firestore deletion error: log it or show alert
                            print("Error deleting unit from Firestore: \(error)")
                        }
                
                }
                
                // Display popover animation on successful deletion
                
            })
            
            self.present(alert, animated: false)
        }
        
        deleteAction.image = UIImage(systemName: "trash")
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction, completeAction])
        configuration.performsFirstActionWithFullSwipe = false
        
        return configuration
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    // MARK: - Helper Methods
    
    func loadData() {
        Task {
            // Attempt to get the current semester, potentially waiting for the user object to be populated.
            // Loop up to 5 times with a small delay (100ms) to account for initial user load latency.
            let maxRetries = 5
            var retries = 0
            var currentSemester: String?
            
            while currentSemester == nil && retries < maxRetries {
                if let semesterRawValue = FirebaseController.shared.user?.currentSemester?.rawValue {
                    currentSemester = semesterRawValue
                    break
                }
                
                // If not found, log and wait for a brief period before retrying
                print("DEBUG: User object not yet available in PlannerVC. Retrying in 0.1s. Retry \(retries + 1) of \(maxRetries)")
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second delay
                retries += 1
            }
            
            // Final check after potential retries
            guard let finalSemester = currentSemester else {
                await MainActor.run {
                    print("Error: Failed to retrieve current semester after multiple retries.")
                    // Display an error to the user if needed, or keep placeholder visible
                    self.placeholderLabel.text = "Error loading user data. Please try again."
                }
                return
            }
            
            // Update labels on the MainActor
            await MainActor.run {
                if FirebaseController.shared.user != nil {
                    self.semesterLabel.text = finalSemester
                    // Assuming FirebaseController.shared.user also holds currentYear
                    self.yearLabel.text = String(CURRENTYEAR)
                }
            }
            
            // Now that we have the semester, we can call the function to fetch units
            await refreshCurrentSemester(currentSemester: finalSemester)
        }
    }
    
    /// Fetches the units for the given semester and updates the UI.
    @MainActor // Using @MainActor ensures all UI updates inside run on the main thread
    func refreshCurrentSemester(currentSemester: String) async {
        do {
            // populate currrent units
            let units = try await FirebaseController.shared.getUnits(semester: currentSemester, year: CURRENTYEAR)
            
            // Write changes to UI
            self.currentUnits = units
            self.plannerTableView.reloadData()
            // hide placeholder label and reveal table view
            placeholderLabel.isHidden = true
            plannerTableView.isHidden = false
            
        } catch {
            // handle no units found in db under uid
            if let unitError = error as? UnitResult, unitError == .notFound {
                print("No current units found for this user")
                self.currentUnits = [] // Clear units if none found
                self.plannerTableView.reloadData()
            } else {
                // Handle any other type of error
                print("An error occurred when attempting to get units for this user \(error)")
            }
            // Ensure UI reflects the empty state after error/not found
            placeholderLabel.isHidden = false
            plannerTableView.isHidden = true
            
        }
    }
    
    func setExpectedCompletionDate() {
        // get and unwrap from user
        guard let totalCredits = FirebaseController.shared.user?.totalDegreeCredits, let creditsCompleted = FirebaseController.shared.user?.creditsCompleted, let currentAcademicSemester = FirebaseController.shared.user?.currentSemester else {
                print("Unable to unwrap total credits and completed credits from user")
                return
            }
        
        // get completion date from utility method
        let expectedCompletionDate = calculateCompletionDate(totalCredits: totalCredits, creditsCompleted: creditsCompleted, currentAcademicSemester: currentAcademicSemester)
        
        // unwrap tuple
        let completionSemester = "\(expectedCompletionDate.completionSemester)".capitalized
        let completionYear = "\(expectedCompletionDate.completionYear)"
        
        // update label
        expectedCompletionLabel.text =  "\(completionYear) \(completionSemester)"
        
    }
    
    func setCreditProgress() {
        // get credits completed and total degree credits from user
        guard let creditsCompleted = FirebaseController.shared.user?.creditsCompleted else {
            print("Unable to unwrap credits completed from user")
            return
        }
        
        // use default value when unwrapping total degree credits
        let totalDegreeCredits = FirebaseController.shared.user?.totalDegreeCredits ?? 0
        
        
        
        // set labels
        if totalDegreeCredits > 0 {
            creditProgressLabel.text = "\(creditsCompleted)/\(totalDegreeCredits) CP"
            let percentageProgress = Double(creditsCompleted) / Double(totalDegreeCredits) * 100
            creditProgressProgressView.progress = Float(percentageProgress) / 100
            
            // calculate remaining credits
            let remainingCredits = totalDegreeCredits - creditsCompleted
            
            // set label
            remainingCreditsLabel.text = "\(remainingCredits) remaining"
            
        } else {
            creditProgressLabel.text = "\(creditsCompleted)/ - CP"
            creditProgressProgressView.progress = 0
            
            // hide remaining label
            remainingCreditsLabel.isHidden = true
        }
    }
    

    
    // MARK: - Navigation
    /*

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller
    }
     */
    

}
