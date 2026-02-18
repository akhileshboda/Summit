//
//  SettingsViewController.swift
//  Summit
//
//  Created by Akhil Boda on 1/10/2025.
//

import UIKit

struct SettingsOption {
    let title: String
    let subtitle: String
    let defaultsKey: String
}

// Data source for the two rows
let settingsData: [SettingsOption] = [
    SettingsOption(
        title: "Show Welcome Message",
        subtitle: "Controls whether you see the motivational message on the Dashboard.",
        defaultsKey: "showWelcomeMessage" // UserDefaults Key 2
    ),
    SettingsOption(
        title: "Show Academic Progress Chart",
        subtitle: "Controls visibility of your Swift Charts.",
        defaultsKey: "showAcademicProgressChart" // UserDefaults Key 1
    )
    
]

// Cell Reuse Identifier
let settingsCellIdentifier = "settingsCell"

class SettingsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, CareerInterestsPickerDelegate {
    
    
    // MARK: - Outlets
    @IBOutlet weak var userProfileStackView: UIStackView!
    @IBOutlet weak var displayNameLabel: UILabel!
    @IBOutlet weak var settingsTableView: UITableView!
    @IBOutlet weak var searchCareerInterestsButton: UIButton!
    @IBOutlet weak var selectedInterestsLabel: UILabel!
    @IBOutlet weak var careerInterestsStackView: UIStackView!
    
    
    // MARK: - Actions
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // set stack view style
        userProfileStackView.layer.cornerRadius = stackViewCornerRadius
        careerInterestsStackView.layer.cornerRadius = stackViewCornerRadius
        careerInterestsStackView.layer.borderWidth = stackViewBorderWidth
        careerInterestsStackView.layer.borderColor = UIColor.secondaryLabel.cgColor
        
        searchCareerInterestsButton.layer.cornerRadius = 8
        searchCareerInterestsButton.layer.borderWidth = 0.5
        searchCareerInterestsButton.layer.borderColor = UIColor.secondaryAccent.cgColor
        
        // register as table view delegate
        settingsTableView.delegate = self
        settingsTableView.dataSource = self
        
        // load selected interests on load
        loadSelectedInterests()
        
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // perform user profile stack view setup
        loadUserProfile()
        
    }
    
    // MARK: - Helper methods
    func loadUserProfile() {
        // retrieve detials from Firebase
        guard let userFirstName = FirebaseController.shared.user?.firstName, let userLastName = FirebaseController.shared.user?.lastName else {
                print ("Error retrieving user profile details")
                return
        }
        
        // update labels
        displayNameLabel.text = "\(userFirstName) \(userLastName)"
    }
    
    // MARK: - Delegate Methods
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // 1. Dequeue the cell, using the built-in Subtitle style.
        let cell = tableView.dequeueReusableCell(withIdentifier: settingsCellIdentifier, for: indexPath) as! SettingsTableViewCell
        
        // 2. Get the corresponding data for the row
        let option = settingsData[indexPath.row]
        
        // 3. Configure the labels
        cell.titleLabel?.text = option.title
        cell.subtitleLabel?.text = option.subtitle
        
        // 4. Create and configure the UISwitch
        if let switchView = cell.settingSwitch {
            switchView.tag = indexPath.row
            
            // 5. Load the current state from UserDefaults and set the switch's initial position
            let isEnabled = UserDefaults.standard.bool(forKey: option.defaultsKey)
            switchView.setOn(isEnabled, animated: false)
            
            // 6. Attach the action handler
            switchView.addTarget(self, action: #selector(switchToggled(_:)), for: .valueChanged)
        }
        
        // Disable selection since the switch controls the action
        cell.selectionStyle = .none
        
        return cell
    }
    
    func careerInterestsPicker(_ picker: UIViewController, didPick interests: [String]) {
        print(String(describing: interests))
        // check child class
        guard picker is CareerInterestsTableViewController else { return }
        
        // check interests array is empty
        guard !interests.isEmpty else {
            // set default button value
            selectedInterestsLabel.isHidden = true
            return
        }
        
        selectedInterestsLabel.text = interests.joined(separator: ", ")
        selectedInterestsLabel.isHidden = false
        
        // also update user async
        Task {
            do {
                print(interests)
                try await FirebaseController.shared.updateCareerInterests(with: interests)
            } catch {
                print("Error updating career interests: \(error)")
            }
        }
    }
    
    // MARK: - Helper
    @objc func switchToggled(_ sender: UISwitch) {
        // Get the index of the row based on the switch's tag
        let rowIndex = sender.tag
        let option = settingsData[rowIndex]
        
        // Get the current state of the switch
        let newState = sender.isOn
        
        // Save the new state to UserDefaults using the corresponding key
        UserDefaults.standard.set(newState, forKey: option.defaultsKey)
        
        // (Optional) Print confirmation
        print("Setting '\(option.title)' updated to: \(newState)")
    }
    
    func loadSelectedInterests() {
        // get from Firebase
        guard let careerInterests = FirebaseController.shared.user?.careerInterests else {
            print("No career interests found")
            return
        }
        
        print("careerInterests: \(careerInterests)")
        selectedInterestsLabel.text = careerInterests.joined(separator: ", ")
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
    }
    

}
