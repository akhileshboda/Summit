//
//  PersonalDetailsViewController.swift
//  Summit
//
//  Created by Akhil Boda on 1/11/2025.
//

import UIKit

class PersonalDetailsViewController: UIViewController, UITextFieldDelegate {
    
    // local variables
    var isFirstNameValid: String?
    var isLastNameValid: String?
    var isEmailAddressValid: String?
    var user: User?
    
    //outlets
    @IBOutlet weak var firstNameTextField: UITextField!
    @IBOutlet weak var lastNameTextField: UITextField!
    @IBOutlet weak var emailAddressTextField: UITextField!
    @IBOutlet weak var firstNameErrorMessage: UILabel!
    @IBOutlet weak var lastNameErrorMessage: UILabel!
    @IBOutlet weak var emailAddressErrorMessage: UILabel!
    @IBOutlet weak var nextButton: UIButton!
    
    // actions
    @IBAction func closeButtonTapped(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        // reset error messages
        resetErrorMessages()
        
        // perform checks on fields
        isFirstNameValid = validateFirstName(firstNameTextField.text!)
        isLastNameValid = validateLastName(lastNameTextField.text!)
        isEmailAddressValid = validateEmail(emailAddressTextField.text!)
        
        if isFirstNameValid != nil  {
            firstNameErrorMessage.text = isFirstNameValid
            firstNameErrorMessage.isHidden = false
        }
        
        if isLastNameValid != nil {
            lastNameErrorMessage.text = isLastNameValid
            lastNameErrorMessage.isHidden = false
        }
        
        if isEmailAddressValid != nil {
            emailAddressErrorMessage.text = isEmailAddressValid
            emailAddressErrorMessage.isHidden = false
        }
        
        // perform segue only if email does not already exists
        if (isFirstNameValid == nil && isLastNameValid == nil && isEmailAddressValid == nil) {
            // performSegue
            self.performSegue(withIdentifier: "showAcademicDetails", sender: nil)
        }
        
        
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        // Show option for user to close registration
        self.sheetPresentationController?.prefersGrabberVisible = true
        
        // Register self as delegate
        [firstNameTextField, lastNameTextField, emailAddressTextField].forEach {
            $0.delegate = self
            $0.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        }
                
        // Initial state
        nextButton.isEnabled = false
        [firstNameErrorMessage, lastNameErrorMessage, emailAddressErrorMessage].forEach {
            $0?.isHidden = true
        }
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(false)
        print(String(describing: user))
    }
    
    // MARK: - Delegate Methods
    @objc func textFieldDidChange(_ textField: UITextField) {
            enableNextButton()
    }
    
    
    
    // MARK: - Helper Methods
    func enableNextButton() {
        // checks for text fields for nil
        let areFieldsFilled = !firstNameTextField.text!.isEmpty && !lastNameTextField.text!.isEmpty && !emailAddressTextField.text!.isEmpty
        nextButton.isEnabled = areFieldsFilled
    }
    
    func resetErrorMessages() {
        // reset first name
        firstNameErrorMessage.text = nil
        firstNameErrorMessage.isHidden = true
        
        // reset last name
        lastNameErrorMessage.text = nil
        lastNameErrorMessage.isHidden = true
        
        // reset email address
        emailAddressErrorMessage.text = nil
        emailAddressErrorMessage.isHidden = true
    }

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        if segue.identifier == "showAcademicDetails" {
            guard let destinationVC = segue.destination as? AcademicDetailsViewController else { print("Unexpected destination view controller.")
                return
            }
            
            
            // assume all validation is completed by now
            guard let firstName = firstNameTextField.text?.capitalized, let lastName = lastNameTextField.text?.capitalized, let emailAddress = emailAddressTextField.text else {
                print("Missing required fields.")
                return
            }
            
            // create partial user
            user = User(firstName: firstName, lastName: lastName, emailAddress: emailAddress)
            
            // pass onto next screen
            destinationVC.user = user
        }
    }
    

}


