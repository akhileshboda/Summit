//
//  UserRegistrationConfirmationViewController.swift
//  Summit
//
//  Created by Akhil Boda on 4/11/2025.
//

import UIKit

// MARK: - Constants
let rows = [
    "First Name",
    "Last Name",
    "Email Address",
    "Degree",
    "Semester",
    "Current Year",
    "Credits Completed",
    "Target WAM",
    "Career Interests",
    "Study Load"
]

class UserRegistrationConfirmationViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    
    // MARK: - Local variables
    var user: User?
    
    // MARK: - Outlets
    @IBOutlet weak var userDetailsTableView: UITableView!
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // register self as delegate
        userDetailsTableView.dataSource = self
        userDetailsTableView.delegate = self

        // Do any additional setup after loading the view.
    }
    
    override func viewDidAppear (_ animated: Bool) {
        super.viewDidAppear(animated)
        
        print(String(describing: user))
    }
    
    // MARK: - Actions
    @IBAction func previousButtonTapped(_ sender: Any) {
        // pop self off nav stack
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func confirmButtonTapped(_ sender: Any) {
        // use firebase controller to upsert new user for authentication and record details in Firestore
    }
    
    @IBAction func closeButtonTapped(_ sender: Any) {
        // close modal
        self.dismiss(animated: true)
    }
    
    
    // MARK: - Delegate Methods
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rows.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "userDetailCell", for: indexPath)
        // disable cell from being tappable
        cell.selectionStyle = .none
        
        // configure cell content view
        var content = cell.defaultContentConfiguration()
        // set content title
        content.text = rows[indexPath.row]
        
        // safely unwrap user
        guard let user else {
            print("Error receiving user details")
            return UITableViewCell()
        }
        
        
        // draw rows accessing user details
        switch indexPath.row {
        case 0: content.secondaryText = user.firstName
        case 1: content.secondaryText = user.lastName
        case 2: content.secondaryText = user.emailAddress
        case 3: content.secondaryText = user.degree?.rawValue
        case 4: content.secondaryText = user.currentSemester?.rawValue
        case 5: content.secondaryText = "\(CURRENTYEAR)"
        case 6: content.secondaryText = "\(user.creditsCompleted ?? 0)"
        case 7: content.secondaryText = "\(user.targetWam ?? 0)"
        case 8: content.secondaryText = user.careerInterests?.joined(separator: ", ")
        case 9: content.secondaryText = "\(user.studyLoad?.rawValue ?? "")"
        default: return UITableViewCell()
        }
        
        cell.contentConfiguration = content
        
        return cell
    }
    
    // MARK: - Helper methods
    /*
    func presentPasswordAlert() {
        let alertController = UIAlertController(
            title: "Create a new password",
            message: "This is the password you will use to log in to Summit.",
            preferredStyle: .alert
        )
        
        // add password text field to the alert
        alertController.addTextField { textField in
            textField.placeholder = "Type password"
            textField.isSecureTextEntry = true
            textField.keyboardType = .default
            textField.returnKeyType = .done
        }
        
        // add retype password text field
        alertController.addTextField { textField in
            textField.placeholder = "Retype password"
            textField.isSecureTextEntry = true
            textField.keyboardType = .default
            textField.returnKeyType = .done
        }
        
        // create OK button action which houses validation logic
        let submitAction = UIAlertAction(
            title: "Submit",
            style: .default
        ) { _ in
            // check that neither field is empty
            guard let passwordTextField = alertController.textFields?.first,
                  let retypePasswordTextField = alertController.textFields?.last else { return }
            
            // check that password == retype password
            
        }
        
        
    }
     */

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        if segue.identifier == "showCreatePasswordVC" {
            guard let destinationVC = segue.destination as? CreatePasswordViewController else {
                print("Unexpected destination VC encountered")
                return
            }
            
            // pass user forward
            destinationVC.user = self.user
            
        }
    }
    

}
