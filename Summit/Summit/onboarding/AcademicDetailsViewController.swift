//
//  AcademicDetailsViewController.swift
//  Summit
//
//  Created by Akhil Boda on 1/11/2025.
//

import UIKit

// MARK: - Constants

// Button placeholders
let DefaultDegreeTitle = "Select Degree"
let DefaultSemesterTitle = "Select Semester"



class AcademicDetailsViewController: UIViewController, UITextFieldDelegate {
    // MARK: - Local variables
    var user: User?
    
    // MARK: - Outlets
    @IBOutlet weak var degreeMenuButton: UIButton!
    @IBOutlet weak var semesterMenuButton: UIButton!
    @IBOutlet weak var currentYearTextField: UITextField!
    @IBOutlet weak var creditsCompletedTextField: UITextField!
    @IBOutlet weak var targetWamTextField: UITextField!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var currentYearErrorLabel: UILabel!
    @IBOutlet weak var creditsCompletedErrorLabel: UILabel!
    @IBOutlet weak var targetWamErrorLabel: UILabel!
    @IBOutlet weak var viewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var mainView: UIView!
    
    
    
    // MARK: - Actions
    @IBAction func closeButtonTapped(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        // reset view constant value to 890
        viewHeightConstraint.constant = 890
        
        // reset error label visibility with each tap
        [currentYearErrorLabel, creditsCompletedErrorLabel, targetWamErrorLabel].forEach {
            $0?.isHidden = true
        }
        
        // validate current year
        let isCurrentYearValid = validateCurrentYear()
        if !isCurrentYearValid {
            currentYearErrorLabel.isHidden = false
            
            // add height to current view height
            viewHeightConstraint.constant += 44
        }
        
        // validate credits completed
        let isCreditsCompletedValid = validateCreditsCompleted()
        if !isCreditsCompletedValid {
            creditsCompletedErrorLabel.isHidden = false
            // add height to current view height
            viewHeightConstraint.constant += 44
        }
        
        // validate target wam
        let isTargetWamValid = validateTargetWam()
        if !isTargetWamValid {
            targetWamErrorLabel.isHidden = false
            // add height to current view height
            viewHeightConstraint.constant += 44
        }
        
        let allFieldsAreValid = isCurrentYearValid && isCreditsCompletedValid && isTargetWamValid
        
        // perform segue onto next vc only if all field are valid
        if allFieldsAreValid {
            self.performSegue(withIdentifier: "showCareerViewController", sender: self)
        }
        
        
    }
    
    // reveal degree menu when button is clicked
    
    @IBAction func previousButtonTapped(_ sender: Any) {
        // return to Personal Details screen
        self.navigationController?.popViewController(animated: true)
        
        // restore academic detials when pushing this controller off the stack
        self.user?.clearAcademicDetails()
    }
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // use form buttons for navigation instead of nav controller
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        
        // Show option for user to close registration
        self.sheetPresentationController?.prefersGrabberVisible = true
        
        // set button borders
        let buttonColor = UIColor.secondaryAccent.cgColor
        degreeMenuButton.layer.borderColor = buttonColor
        degreeMenuButton.layer.borderWidth = 0.5
        degreeMenuButton.layer.cornerRadius = 8.0
        semesterMenuButton.layer.borderColor = buttonColor
        semesterMenuButton.layer.borderWidth = 0.5
        semesterMenuButton.layer.cornerRadius = 8.0
        
        // Set initial button titles and load menus
        degreeMenuButton.setTitle(DefaultDegreeTitle, for: .normal)
        semesterMenuButton.setTitle(DefaultSemesterTitle, for: .normal)
        loadMenu(button: degreeMenuButton)
        loadMenu(button: semesterMenuButton)
        
        // Register self as delegate
        [currentYearTextField, creditsCompletedTextField, targetWamTextField].forEach {
            $0.delegate = self
            $0.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        }
        
        // Create a Tap Gesture Recognizer
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        
        // Connect gesture to main view
        mainView.addGestureRecognizer(tapGesture)
        
        // hide error labels on screen load
        currentYearErrorLabel.isHidden = true
        creditsCompletedErrorLabel.isHidden = true
        targetWamErrorLabel.isHidden = true

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(false)
        print(String(describing: user))
    }
    
    // MARK: - Delegate methods
    // Called when any connected text field detects text changes.
    @objc func textFieldDidChange(_ textField: UITextField) {
       enableNextButton()
    }
    
    // This delegate method is called when the user taps the Return key
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            // Dismiss the keyboard
            textField.resignFirstResponder()
            
            // This line indicates that the delegate has handled the return key press
            return true
        }
    

    
    
    // MARK: - Helper methods
    // load a button's menu options
    func loadMenu(button: UIButton) {
        // define options
        var actions: [UIAction] = []
        var options: [String] = []
        var menuTitle: String
        
        switch button {
        case degreeMenuButton:
            options = Degree.allCases.map { $0.rawValue }
            menuTitle = "Select a degree"
            
            
        case semesterMenuButton:
            options = Semester.allCases.map { $0.rawValue }
            menuTitle = "Select a semester"
            
            
        default:
            return
            
        }
        
        for option in options {
            // create new UIAction
            let action = UIAction(title: "\(option)") { action in
                button.setTitle("\(option)", for: .normal)
            }
            
            // append UI Action to actions
            actions.append(action)
        }
        
        let menu = UIMenu(title: menuTitle, children: actions)
        
        // create menu
        let uiMenu = menu
        
        // assign menu to dropdown button
        button.menu = uiMenu
        
        // reveal menu on tap
        button.showsMenuAsPrimaryAction = true
        
        // set selected option as selected title
        button.changesSelectionAsPrimaryAction = true
    }
    
    func enableNextButton() {
       
       // Check Text Fields (ensure they are not nil or empty after trimming whitespace)
       let isCurrentYearFilled = !(currentYearTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
       let isCreditsCompletedFilled = !(creditsCompletedTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
       let isTargetWamFilled = !(targetWamTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
       
       // Combine all conditions
       let isFormValid = isCurrentYearFilled && isCreditsCompletedFilled && isTargetWamFilled
       
       // Update the button state and appearance
       nextButton.isEnabled = isFormValid
    }
    
    // check current year is a reasonable input
    func validateCurrentYear() -> Bool {
        guard let year = Int(currentYearTextField.text!) else {
            print("Error parsing current year")
            return false
        }
        return (1...10).contains(year)
        
    }
    
    // check credits completed is a reasonable input based on current year
    func validateCreditsCompleted() -> Bool {
        guard let currentYear = Int(currentYearTextField.text!) else {
            print("Error parsing current year")
            return false
        }
        
        guard let credits = Int(creditsCompletedTextField.text!) else {
            print("Error parsing credits completed")
            return false
        }
        
        // ensure that units are within a range based on entered current year
        let minCredits = (currentYear - 1) * MAXCREDITSPERYEAR
        print(String(minCredits))
        
        let maxCredits = currentYear * MAXCREDITSPERYEAR
        
        let evaluateCreditPoints = (credits >= minCredits) && (credits <= maxCredits)
        return evaluateCreditPoints
    }
    
    // check target wam is a reasonable input
    func validateTargetWam() -> Bool {
        guard let wam = Double(targetWamTextField.text!) else {
            print("Error parsing target WAM")
            return false
        }
        
        return (wam >= 0) && (wam <= 100.0)
    }
    
   // Helper method to handle the tap gesture
    @objc func dismissKeyboard() {
        // This tells the main view to find whatever control is currently the first responder
        // (i.e., the one with the keyboard open) and force it to resign.
        view.endEditing(true)
    }
    
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        if segue.identifier == "showCareerViewController" {
            guard let destinationVC = segue.destination as? CareerGoalsViewController else {
                print("Unexpected VC encountered")
                return
            }
            
            guard let degree = Degree(rawValue: degreeMenuButton.titleLabel?.text ?? ""),
                  let semester = Semester(rawValue: semesterMenuButton.titleLabel?.text ?? ""),
                  let currentYear: Int = Int(currentYearTextField.text ?? ""),
                  let creditsCompleted = Int(creditsCompletedTextField.text ?? ""),
                  let targetWam = Double(targetWamTextField.text ?? "")
            else {
                print("An error occurred trying to parse form data")
                return
            }
            
            // safely update user model
            user?.degree = degree
            user?.currentSemester = semester
            user?.currentYear = currentYear
            user?.creditsCompleted = creditsCompleted
            user?.targetWam = targetWam
            
            // pass updated partial user model onto the next screen
            destinationVC.user = user
            
        }
    }
    
}
