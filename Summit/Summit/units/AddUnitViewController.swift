//
//  AddUnitViewController.swift
//  Summit
//
//  Created by Akhil Boda on 18/10/2025.
//

import UIKit

class AddUnitViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    // MARK: - Local variables
    // constant options for year in yearPickerView
    let years = Array(2020...(Calendar.current.component(.year, from: Date())) + 3)
    let marks = Array(0...100)   // 0–100 options for picker
    
    // VC outlets
    @IBOutlet weak var unitCodeField: UITextField!
    @IBOutlet weak var unitNameField: UITextField!
    @IBOutlet weak var creditPointsField: UITextField!
    @IBOutlet weak var yearPickerView: UIPickerView!
    @IBOutlet weak var semesterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var statusSegmentedControl: UISegmentedControl!
    @IBOutlet weak var markPickerView: UIPickerView!
    @IBOutlet weak var gradeLetterLabel: UILabel!
    @IBOutlet weak var notesTextField: UITextField!
    
    // error message outlets
    @IBOutlet weak var unitCodeErrorLabel: UILabel!
    @IBOutlet weak var unitNameErrorLabel: UILabel!
    @IBOutlet weak var creditPointsErrorLabel: UILabel!
    
    
    @IBOutlet weak var addUnitButton: UIButton!
    @IBOutlet weak var clearUnitDetailsButton: UIButton!
    
    // MARK: actions
    
    @IBAction func addButtonTapped(_ sender: Any) {
        // Reset any previous highlights
        resetFieldStyles()
        
        // Validation
        guard validateForm() else {
            let alert = Utilities.shared.displayAlert(title: "Incomplete Form", message: "Please check the highlighted fields.", dismissText: "Dismiss")
            present(alert, animated: true, completion: nil)
            return
        }
        
        // performSegue to confirm VC
        performSegue(withIdentifier: "showUnitConfirmation", sender: self)
    }
    
    // clears form data
    @IBAction func clearButtonTapped(_ sender: Any) {
        resetFieldStyles()
        
        unitCodeField.text = ""
        unitNameField.text = ""
        creditPointsField.text = ""
        yearPickerView.selectRow(0, inComponent: 0, animated: false)
        semesterSegmentedControl.selectedSegmentIndex = 0
        statusSegmentedControl.selectedSegmentIndex = 0
        creditPointsField.text = ""
        notesTextField.text = ""
    }
    
    // Action controls visibility of gradePickerView dependent of if the unit is completed
    @IBAction func statusSegmentChanged(_ sender: Any) {
        let isCompleted = statusSegmentedControl.titleForSegment(
            at: statusSegmentedControl.selectedSegmentIndex
        ) == "Completed"
        
        markPickerView.isUserInteractionEnabled = isCompleted
        markPickerView.alpha = isCompleted ? 1.0 : 0.5
        gradeLetterLabel.isHidden = !isCompleted

        if isCompleted {
            updateGradeLetterLabel()
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        yearPickerView.delegate = self
        yearPickerView.dataSource = self
        markPickerView.delegate = self
        markPickerView.dataSource = self
        
        [unitCodeErrorLabel, unitNameErrorLabel, creditPointsErrorLabel].forEach {
            $0?.isHidden = true
        }
        
            
            // Default year = current year
            //let currentYear = Calendar.current.component(.year, from: Date())
            if let index = years.firstIndex(of: CURRENTYEAR) {
                yearPickerView.selectRow(index, inComponent: 0, animated: false)
            }
            let selYear = years[yearPickerView.selectedRow(inComponent: 0)]
            updateStatusAvailability(forYear: selYear)
            
            // Default mark for completed units (e.g. 75)
            if let defaultRow = marks.firstIndex(of: 75) {
                markPickerView.selectRow(defaultRow, inComponent: 0, animated: false)
            }
            updateGradeLetterLabel()
            
            // Initially hide/disable grade controls unless "Completed"
            statusSegmentChanged(statusSegmentedControl as Any)
        // Do any additional setup after loading the view.
    }
    
    // MARK: delegate methods
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == yearPickerView {
            return years.count
        } else if pickerView == markPickerView {
            return marks.count
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == yearPickerView {
            return String(years[row])
        } else if pickerView == markPickerView {
            return String(marks[row])
        }
        return nil
    }
    
    //delegate method — when user picks a new year
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == yearPickerView {
              let selectedYear = years[row]
              updateStatusAvailability(forYear: selectedYear)
          } else if pickerView == markPickerView {
              updateGradeLetterLabel()
          }
    }
    
    // MARK: helper methods
    
    func validateForm() -> Bool {
        var isValid = true
        
        // Checks for empty values
        guard unitCodeField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            // set and display error message
            unitCodeErrorLabel.text = "Please enter a unit code"
            unitCodeErrorLabel.isHidden = false
            
            return false
            
        }
        
        guard unitNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            // set and display error message
            unitNameErrorLabel.text = "Please enter a unit name"
            unitNameErrorLabel.isHidden = false
            
            return false
            
        }
        
        guard creditPointsField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            // display error message
            creditPointsErrorLabel.isHidden = false
            
            return false
            
        }
        
        
        if !UnitValidator.isValidUnitCode(unitCodeField.text) {
            highlightError(unitCodeField)
            // Set and display error label
            unitCodeErrorLabel.text = "Please enter a valid unit code"
            unitCodeErrorLabel.isHidden = false
            
            
            isValid = false
        }
        
        if !UnitValidator.isValidUnitName(unitNameField.text) {
            highlightError(unitNameField)
            unitNameErrorLabel.text = "Please enter a valid unit name"
            unitNameErrorLabel.isHidden = false
            
            isValid = false
        }
        
        if !UnitValidator.isValidCreditPoints(creditPointsField.text) {
            creditPointsErrorLabel.isHidden = false
            
            isValid = false
        }
        
        return isValid
    }
    
    /// Returns the index of the segment whose title matches `title` (case-insensitive), or nil.
    private func indexOfSegment(withTitle title: String) -> Int? {
        for i in 0 ..< statusSegmentedControl.numberOfSegments {
            if statusSegmentedControl.titleForSegment(at: i)?.lowercased() == title.lowercased() {
                return i
            }
        }
        return nil
    }

    /// Update availability of status segments based on selected year relative to current year.
    ///
    /// - Past years (< currentYear): only "Completed"
    /// - Current year (== currentYear): all segments
    /// - Future years (> currentYear): only "Planned" and "Enrolled"
    func updateStatusAvailability(forYear year: Int) {
        
        let currentYear = Calendar.current.component(.year, from: Date())

        // find indexes for the segments we care about (safe lookups)
        let completedIdx = indexOfSegment(withTitle: "Completed")
        let plannedIdx   = indexOfSegment(withTitle: "Planned")
        let enrolledIdx  = indexOfSegment(withTitle: "Enrolled")

        // Determine which indexes should be enabled
        var enabledIndexes = Set<Int>()

        if year < currentYear {
            // Past years -> only Completed
            if let idx = completedIdx { enabledIndexes.insert(idx) }
        } else if year == currentYear {
            // Current year -> all segments enabled
            for i in 0 ..< statusSegmentedControl.numberOfSegments { enabledIndexes.insert(i) }
        } else { // year > currentYear
            // Future years -> Planned + Enrolled only
            if let p = plannedIdx { enabledIndexes.insert(p) }
            if let e = enrolledIdx { enabledIndexes.insert(e) }
        }

        // Apply enable/disable to segments
        for i in 0 ..< statusSegmentedControl.numberOfSegments {
            let shouldEnable = enabledIndexes.contains(i)
            statusSegmentedControl.setEnabled(shouldEnable, forSegmentAt: i)
        }

        // If current selected segment is disabled, choose a sensible default:
        if !enabledIndexes.contains(statusSegmentedControl.selectedSegmentIndex) {
            // Preferred defaults:
            // - Past -> Completed
            // - Future -> Planned (fall back to Enrolled if Planned not present)
            // - Current -> first segment (already handled by enabledIndexes containing all)
            if year < currentYear, let completed = completedIdx {
                statusSegmentedControl.selectedSegmentIndex = completed
            } else if year > currentYear {
                if let planned = plannedIdx {
                    statusSegmentedControl.selectedSegmentIndex = planned
                } else if let enrolled = enrolledIdx {
                    statusSegmentedControl.selectedSegmentIndex = enrolled
                } else {
                    // fallback to first enabled segment if neither planned/enrolled exist
                    if let firstEnabled = enabledIndexes.sorted().first {
                        statusSegmentedControl.selectedSegmentIndex = firstEnabled
                    }
                }
            } else {
                // current year fallback
                statusSegmentedControl.selectedSegmentIndex = 0
            }

            // Ensure any dependent UI updates run:
            statusSegmentChanged(statusSegmentedControl ?? "")

        }
        /*

        // Apply enable/disable to segments
        for i in 0 ..< statusSegmentedControl.numberOfSegments {
            let shouldEnable = enabledIndexes.contains(i)
            statusSegmentedControl.setEnabled(shouldEnable, forSegmentAt: i)
        }

        // If current selected segment is disabled, choose a sensible default:
        if !enabledIndexes.contains(statusSegmentedControl.selectedSegmentIndex) {
            // Preferred defaults:
            // - Past -> Completed
            // - Future -> Planned (fall back to Enrolled if Planned not present)
            // - Current -> first segment (already handled by enabledIndexes containing all)
            if year < currentYear, let completed = completedIdx {
                statusSegmentedControl.selectedSegmentIndex = completed
            } else if year > currentYear {
                if let planned = plannedIdx {
                    statusSegmentedControl.selectedSegmentIndex = planned
                } else if let enrolled = enrolledIdx {
                    statusSegmentedControl.selectedSegmentIndex = enrolled
                } else {
                    // fallback to first enabled segment if neither planned/enrolled exist
                    if let firstEnabled = enabledIndexes.sorted().first {
                        statusSegmentedControl.selectedSegmentIndex = firstEnabled
                    }
                }
            } else {
                // current year fallback
                statusSegmentedControl.selectedSegmentIndex = 0
            }

            // Ensure any dependent UI updates run:
            statusSegmentChanged(statusSegmentedControl ?? "")
         */
        // Apply enable/disable
        for i in 0 ..< statusSegmentedControl.numberOfSegments {
            let shouldEnable = enabledIndexes.contains(i)
            statusSegmentedControl.setEnabled(shouldEnable, forSegmentAt: i)
        }

        // Fix invalid current selection
        if !enabledIndexes.contains(statusSegmentedControl.selectedSegmentIndex),
           let firstEnabled = enabledIndexes.sorted().first {
            statusSegmentedControl.selectedSegmentIndex = firstEnabled
        }

        // Keep grade UI in sync
        statusSegmentChanged(statusSegmentedControl ?? "")
        
        
    }
    
    // Method highlights fields and/or picker views that require user attention
    func highlightError(_ field: UIView?) {
        guard let field = field else { return }
        
        // Base styling
        field.layer.borderColor = UIColor.systemRed.cgColor
        field.layer.borderWidth = 1.0
        field.layer.cornerRadius = 6.0
        
        // Add a subtle red tint for pickers or non-field views
        if field is UIPickerView {
            field.backgroundColor = UIColor.systemRed.withAlphaComponent(0.15)
        }
        
        // Optional subtle shake animation for all interactive elements
        let animation = CABasicAnimation(keyPath: "position")
        animation.duration = 0.05
        animation.repeatCount = 2
        animation.autoreverses = true
        animation.fromValue = NSValue(cgPoint: CGPoint(x: field.center.x - 5, y: field.center.y))
        animation.toValue = NSValue(cgPoint: CGPoint(x: field.center.x + 5, y: field.center.y))
        field.layer.add(animation, forKey: "position")
    }
    
    // Method restores UIViews to original colour
    func resetFieldStyles() {
        [unitCodeField, unitNameField, creditPointsField].forEach {
            $0?.layer.borderColor = UIColor.clear.cgColor
            $0?.layer.borderWidth = 0
        }
        [unitCodeErrorLabel, unitNameErrorLabel, creditPointsErrorLabel].forEach {
            $0?.isHidden = true
        }
    }
    
    
    /**
     Constructs and returns a `Unit` instance based on the current values
     entered in the Add Unit form.

     - Returns: A fully populated `Unit` object built from the form fields.
     
     This helper encapsulates the logic for translating user interface
     selections (text fields, segmented controls, picker views) into a
     data model object. It ensures that:
       • All string inputs are trimmed of whitespace.
       • Optional fields (e.g. grade, notes) are handled safely.
       • Default values are provided where necessary.
     
     Calling this method centralises data construction, improving
     separation of concerns between validation, navigation, and data
     persistence.
     */
    func buildUnit() -> Unit {
        // Asserting in this function as previous helper function check for nil safety
        // Each text field is trimmed to remove leading/trailing whitespace.
        // Default values are applied where data may be incomplete.
        
        // retrieve and clean unit code
        let unitCode = unitCodeField!.text!.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        // retrieve and clean unit name
        let unitName = unitNameField.text!.trimmingCharacters(in: .whitespacesAndNewlines).capitalized
        // retrieve and clean credit points
        let creditPoints = Int(creditPointsField.text!.trimmingCharacters(in: .whitespacesAndNewlines))!
        // Retrieve the selected year from the year picker.
        let selectedYear = years[yearPickerView.selectedRow(inComponent: 0)]
        // Retrieve the selected semester text ("S1", "S2", "SUM", or "WTR").
        let selectedSemester = semesterSegmentedControl.titleForSegment(
            at: semesterSegmentedControl.selectedSegmentIndex
        )!
        // cast to Semester enum type
        let semesterEnum = Semester(rawValue: selectedSemester)! // allow force unwrap as being controlled by other functions
        
        // Retrieve the selected status ("Planned", "Enrolled", "Completed", etc.)
        let status = statusSegmentedControl.titleForSegment(
            at: statusSegmentedControl.selectedSegmentIndex
        )!
        
        // Retrieve mark value only if the status indicates the unit is completed.
        // Otherwise, leave mark as nil.
        var mark: String? = nil
        if status == "Completed" {
            let selectedRow = markPickerView.selectedRow(inComponent: 0)
            if selectedRow >= 0 && selectedRow < marks.count {
                mark = String(marks[selectedRow])
            }
        }
        // retrieve and clean notes
        let notes = notesTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Construct and return the Unit object.
        let unit = Unit(
            unitCode: unitCode,
            unitName:  unitName,
            creditPoints:  creditPoints,
            year:  selectedYear,
            semester:  semesterEnum,
            status:  status,
            mark: mark,
            notes: notes
        )
        
        return unit
    }
    
    func updateGradeLetterLabel() {
        let row = markPickerView.selectedRow(inComponent: 0)
        guard row >= 0 && row < marks.count else {
            gradeLetterLabel.text = "--"
            return
        }

        let mark = marks[row]
        let band = Grade.from(mark: mark)
        gradeLetterLabel.text = "\(mark) (\(band.rawValue))"
    }


    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // safely unwrap segue,
        guard segue.identifier == "showUnitConfirmation" else { print("Segue Identifier not correct"); return }
        
        let newUnit = buildUnit()
        
        // safely unwrap vc
        if let destinationVC = segue.destination as? ConfirmUnitDetailsViewController {
            destinationVC.unit = newUnit
            destinationVC.presentingVCNavController = self.navigationController
        }
    }
    

}
