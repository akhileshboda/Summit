//
//  CareerViewController.swift
//  Summit
//
//  Created by Akhil Boda on 1/11/2025.
//

import UIKit

class CareerGoalsViewController: UIViewController, CareerInterestsPickerDelegate, UINavigationControllerDelegate {
    // MARK: - Local variables
    // using property observer closure to control next button state
    var selectedInterests: [String] = []
    var user: User?
    
    // MARK: - outlets
    @IBOutlet weak var searchCareerInterestsButton: UIButton!
    @IBOutlet weak var selectedInterestsLabel: UILabel!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var studyLoadSegmentedControl: UISegmentedControl!
    
    
    // MARK: - Actions
    @IBAction func closeButtonTapped(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func previousButtonTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
        
        // restore academic detials when pushing this controller off the stack
        self.user?.clearCareerGoals()
    }
    
    
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        
        // set button properties
        let buttonColor = UIColor.secondaryAccent.cgColor
        searchCareerInterestsButton.layer.borderColor = buttonColor
        searchCareerInterestsButton.layer.borderWidth = 0.5
        searchCareerInterestsButton.layer.cornerRadius = 8
        
        // hide selected interests label
        selectedInterestsLabel.isHidden = true
        
        // set study load options
        let options = StudyLoad.allCases.map { $0.rawValue }
        studyLoadSegmentedControl.removeAllSegments()
        options.enumerated().forEach { index, option in
            studyLoadSegmentedControl.insertSegment(withTitle: option, at: index, animated: false)
        }
        studyLoadSegmentedControl.selectedSegmentIndex = 1

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(false)
        print(String(describing: user))
    }
    
    // MARK: - Delegate methods
    // Selected results appear on screen
    func careerInterestsPicker(_ picker: UIViewController, didPick interests: [String]) {
        print(String(describing: interests))
        // check child class
        guard picker is CareerInterestsTableViewController else { return }
        
        // check interests array is empty
        guard !interests.isEmpty else {
            // set default button value
            selectedInterestsLabel.isHidden = true
            nextButton.isEnabled = false
            return
        }
        
        selectedInterestsLabel.text = interests.joined(separator: ", ")
        selectedInterestsLabel.isHidden = false
        
        // control state of next button based on if interests have been selected
        nextButton.isEnabled = true
        
        
    }
    

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        // Use segue to register self as delegate for Career Interests TVC
        if segue.identifier == "showCareerInterestsTVC" {
            if let navController = segue.destination as? UINavigationController, let careerInterestsTVC = navController.viewControllers.first as? CareerInterestsTableViewController {
                // register self as delegate
                careerInterestsTVC.delegate = self
            }
            
        }
        
        if segue.identifier == "showConfirmation" {
            guard let destinationVC = segue.destination as? UserRegistrationConfirmationViewController else {
                print("Unexpected destination vc encountered")
                return
            }
            
            let selectedInterests: [String] = selectedInterestsLabel.text?.split(separator: ", ").map(String.init) ?? []
            self.user?.careerInterests = selectedInterests
            self.user?.studyLoad = StudyLoad(rawValue: studyLoadSegmentedControl.titleForSegment(at: studyLoadSegmentedControl.selectedSegmentIndex) ?? "")
            
            // pass user onto next screen
            destinationVC.user = self.user
        }
    }
    

}
