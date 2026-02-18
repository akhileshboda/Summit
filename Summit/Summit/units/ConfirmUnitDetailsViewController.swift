//
//  ConfirmUnitDetailsViewController.swift
//  Summit
//
//  Created by Akhil Boda on 19/10/2025.
//

import UIKit

class ConfirmUnitDetailsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    // CLASS VARIABLES
    // table row names
    let rows = ["Unit Code", "Unit Name", "Credit Points", "Year", "Semester", "Status", "Grade", "Notes"]
    // set by passing Unit from previous AddUnitVC
    var unit: Unit?
    
    // take presentingVC navController to push back to once unit confirmed
    var presentingVCNavController: UINavigationController?
    
    // VC outlets
    @IBOutlet weak var unitDetailsTableView: UITableView!
    
    // actions
    @IBAction func cancelButtonTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func confirmButtonTapped(_ sender: Any) {
        // ger uid from FirebaseController
        guard let uid = FirebaseController.shared.authUser?.uid else { print("Error getting uid from FirebaseController when added new unit") ; return }
        
        // Perform adding unit to Firestore
        // Wrap task for async execution
        Task {
            do {
                // force unwrap as optional unwrapping is done by other functions
                // capture enum result
                let result: UnitResult = try await FirebaseController.shared.addUnit(uid: uid, unit: unit!)
                if result == .uploadSuccess {
                    // Print success message to console
                    print("Successfully added unit to Firestore under user: \(uid)")
                    // display alert for confirmation
                    presentSuccessAlert()
                } else { // inform the user there was an error adding the unit to Firestore
                    let alert = Utilities.shared.displayAlert(title: "Unable to new unit", message: "Sorry, looks like that unit has already been added. \nPlease try again.", dismissText: "Dismiss")
                    present(alert, animated: false)
                    print("Error adding unit to Firestore: \(result)")
                    
                    
                }
            } catch {
                print("Error adding unit to Firestore: \(error)")
                // present alert when error is thrown because unit already exists
                
                if error as? UnitResult == .alreadyExists {
                    // display error alert
                    let alert = Utilities.shared.displayAlert(title: "Unit already exists", message: "It looks like the unit you are tyring to add already exists!", dismissText: "Dismiss")
                    
                    // Present error alert to user
                    present(alert, animated: false)
                    
                } else { // Any other reason for error
                    let alert = Utilities.shared.displayAlert(title: "Error adding new unit", message: "Oops! Looks like something went wrong. Please try again later.", dismissText: "Dismiss")
                    
                    // Present error alert to user
                    present(alert, animated: false)
                    
                }
            }
        }
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // register self as table view delegates
        unitDetailsTableView.delegate = self
        unitDetailsTableView.dataSource = self

        // Do any additional setup after loading the view.
    }
    
    // MARK: - TableView Delegate methods
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "unitDetailCell", for: indexPath)
           cell.selectionStyle = .none

           var content = cell.defaultContentConfiguration()
           content.text = rows[indexPath.row]
           content.secondaryTextProperties.numberOfLines = 0

           guard let unit else {
               content.secondaryText = "—"
               cell.contentConfiguration = content
               return cell
           }

           switch indexPath.row {
           case 0: content.secondaryText = unit.unitCode
           case 1: content.secondaryText = unit.unitName
           case 2: content.secondaryText = "\(unit.creditPoints)"
           case 3: content.secondaryText = "\(unit.year)"
           case 4: content.secondaryText = unit.semester.rawValue
           case 5: content.secondaryText = unit.status
           case 6: content.secondaryText = "\(unit.mark ?? "-")"
           case 7: content.secondaryText = (unit.notes?.isEmpty == false ? unit.notes! : "—")
           default: content.secondaryText = "—"
           }

           cell.contentConfiguration = content
           return cell
    }
    
    // MARK: - Helper methods
    
    


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    func presentSuccessAlert() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .alert)
        // programmatically creating a label to hold image and message
        let attachment = NSTextAttachment()
        attachment.image = UIImage(systemName: "checkmark.circle.fill")?
            .withTintColor(.systemGreen, renderingMode: .alwaysOriginal)

        let msg = NSMutableAttributedString(attachment: attachment)
        msg.append(NSAttributedString(string: "  Unit added successfully",
                                      attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .semibold)]))
        alert.setValue(msg, forKey: "attributedMessage")

        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.dismiss(animated: true) {
                // navigate to root vc on completion
                self.presentingVCNavController?.popToRootViewController(animated: true)
            }
        })

        present(alert, animated: true)
    }

}
