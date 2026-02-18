//
//  LoginViewController.swift
//  Summit
//
//  Created by Akhil Boda on 11/9/2025.
//

import UIKit
import FirebaseAuth


class LoginViewController: UIViewController, UITextFieldDelegate, AuthenticationListener {
    //properties
    private var didRouteAfterAuth = false

    
    // delegate methods
    // Called whenever auth state changes (signed in/out)
    func onAuthStateChanged(user: FirebaseAuth.User?) {
        guard user != nil else { return } // signed out? -> nil
        
        // Prevent multiple/early segues by checking didRouteAfterAuth
            if !didRouteAfterAuth {
                didRouteAfterAuth = true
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
            }
    }
    
    
    // outlets
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var errorLabel: UILabel!
    
    
    // actions
    @IBAction func didTapLogin(_ sender: Any) {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            let alert = Utilities.shared.displayAlert(title: "Invalid Input", message: "Please enter both email and passowrd.", dismissText: "Dismiss")
            self.present(alert, animated: true)
            return
        }
        
        // Listen for auth changes before signing in
        FirebaseController.shared.startAuthListener(listener: self)
        
        Task {
            do {
                let user = try await FirebaseController.shared.signIn(email: email, password: password)
                print("Successfully signed in: \(user.email ?? "no email")")
                // Auth listener will handle navigation
                
                
            } catch {
                print("Sign in failed: \(error.localizedDescription)")
                // Toggle error message
                errorLabel.isHidden = false
                // Display alert
                let alert = Utilities.shared.displayAlert(title: "Invalid Email or Password", message: "Please check your details and try again.", dismissText: "Dismiss")
                self.present(alert, animated: true)

            }
        }
        
        
    }
    
    @IBAction func didTapRegister(_ sender: Any) {
        
        // instantiate and navigate to registration vc
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destinationVC:UIViewController = storyboard.instantiateViewController(withIdentifier: "UserRegistrationPersonalDetails")
        // start new navController
        let navController = UINavigationController(rootViewController: destinationVC)
        navController.modalPresentationStyle = .formSheet
        self.present(navController, animated: true)
        
        /*
        guard let email = emailTextField.text, !email.isEmpty,
          let password = passwordTextField.text, !password.isEmpty else {
            let alert = Utilities.shared.displayAlert(title: "Invalid Input", message: "Please enter email and password", dismissText: "Dismiss")
            self.present(alert, animated: true)
            return
        }
            FirebaseController.shared.startAuthListener(listener: self)
            
            Task {
                do {
                    let user = try await FirebaseController.shared.register(email: email, password: password)
                    print("Successfully registered: \(user.email ?? "no email")")
                    errorLabel.isHidden = true
                    // Auth listener will handle navigation
                    
                } catch {
                    print("Registration failed: \(error.localizedDescription)")
                    // Toggle error message on
                }
            }
         */
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        emailTextField.delegate = self
        passwordTextField.delegate = self
        didRouteAfterAuth = false            // reset guard each time login is displayed
        // show modal grabber - only if presented modally (done via IB Segue)
        self.sheetPresentationController?.prefersGrabberVisible = true
    }
    
    // Cleanup, prevent misfires
    deinit { FirebaseController.shared.stopAuthListener() }

    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    

    
    // MARK: - Navigation
    

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        }
        
    }
