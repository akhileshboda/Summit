//
//  CreatePasswordViewController.swift
//  Summit
//
//  Created by Akhil Boda on 4/11/2025.
//
/*
 To do:
 - check password is more than 6 characters
 
 */

import UIKit
import FirebaseAuth

class CreatePasswordViewController: UIViewController {
    // MARK: - Local variables
    var user: User?
    
    // MARK: - Outlets
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var retypePasswordTextField: UITextField!
    @IBOutlet weak var errorMessageLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    // MARK: - Actions
    @IBAction func submitButtonTapped(_ sender: Any) {
        // validate passwords
        guard validatePasswords() else { return }
        
        // safely unwrap user
        guard let user = self.user else {
            print("An error occurred while trying to unwrap user")
            return
        }
        
        let email = user.emailAddress
        guard let password = self.passwordTextField.text else {
            print("An error occurred while parsing password")
            return
        }

        
        Task {
            // set loading on
            await MainActor.run {
                setLoading(true)
            }
            
            do {
                // register new user
                let newUser = try await FirebaseController.shared.register(email: email, password: password)
                    
                let uid = newUser.uid
                
                // add details for new user in firestore
                try await FirebaseController.shared.saveUser(user: user, for: uid)
                
                // set user
                try await FirebaseController.shared.setUser()
                
                // set loading off
                setLoading(false)
                
                // Get the current scene window
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = windowScene.windows.first(where: { $0.isKeyWindow })
                else {
                    return
                }
                
                // navigate tab bar controller
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let destinationVC = storyboard.instantiateViewController(withIdentifier: "TabBarController")
                
                // set tab bar controller as current window's root vc
                window.rootViewController = destinationVC
                
                // Add a smooth animation for the transition
                UIView.transition(with: window,
                                  duration: 0.5,
                                  options: .transitionCrossDissolve,
                                  animations: {},
                                  completion: nil)
                
            } catch let error as NSError { // cast error as NSError and instantiate as Firebase AuthError to facilitate evaluation
                if let emailAlreadyInUse = AuthErrorCode(rawValue: error.code) {
                    // display alert if email already exists
                    let alert  = Utilities.shared.displayAlert(title: "Email Already Exists", message: "An account already exists with this email. Please try again with a different address.", dismissText: "Dismiss")
                    self.present(alert, animated: true)
                }
                
                setLoading(false)
                
            } catch {
                // catch all other errors throws wtih Firebase methods
                setLoading(false)
                print("An error occurred while creating user: \(error.localizedDescription)")
            }
        }
        
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.sheetPresentationController?.prefersGrabberVisible = true
        self.sheetPresentationController?.detents = [.medium()]
        
        errorMessageLabel.isHidden = true
        
        activityIndicator.isHidden = true
        
        // connect listener using objc runtime env
        [passwordTextField ,retypePasswordTextField].forEach {
            $0.addTarget(self, action: #selector(enableSubmitButton), for: .editingChanged)
        }
    }
    
    @objc func enableSubmitButton() {
        // unwrap password
        let password = passwordTextField.text ?? ""
        let retypePassword = retypePasswordTextField.text ?? ""
        
        let areFieldsFilled = !password.isEmpty && !retypePassword.isEmpty
        
        guard areFieldsFilled else {
            submitButton.isEnabled = false
            return
        }
        
        submitButton.isEnabled = true
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print(String(describing: user))
        
    }
    
    // MARK: - Helper methods
    func setLoading(_ loading: Bool) {
        if loading {
            // hide button
            submitButton.isHidden = true
            
            // start animating
            activityIndicator.startAnimating()
            activityIndicator.isHidden = false
        }
        else {
            // stop animating
            activityIndicator.stopAnimating()
            activityIndicator.isHidden = true
            
            // show button
            submitButton.isHidden = false
        }
    }
    
    func validatePasswords() -> Bool {
        // check password match,
        guard passwordTextField.text == retypePasswordTextField.text else {
            // set error message text
            errorMessageLabel.text = "Passwords do not not match. Please try again."
            errorMessageLabel.isHidden = false
            return false
        }
        
        guard passwordTextField.text!.count >= 6 else {
            errorMessageLabel.text = "Password must be at least 6 characters long."
            errorMessageLabel.isHidden = false
            return false
        }
        
        // otherwise they match and hide error label
        errorMessageLabel.isHidden = true
        
        return true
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
