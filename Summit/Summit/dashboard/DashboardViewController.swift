//
//  DashboardViewController.swift
//  Summit
//
//  Created by Akhil Boda on 11/9/2025.
//

import UIKit

// MARK: - Protocols

class DashboardViewController: UIViewController, UnitListener {
    
    
    // MARK: Local variables
    // View to inform DashboardVC that it is the delegate
    //weak var academicDelegate: DashboardAcademicDelegate?
    
    // MARK: - Outlets
    @IBOutlet weak var welcomeTextField: UILabel!
    @IBOutlet weak var welcomeStackView: UIStackView!
    @IBOutlet weak var academicTrendStackView: UIStackView!
    
    @IBOutlet weak var gpaStackView: UIStackView!
    @IBOutlet weak var gpaValueLabel: UILabel!
    @IBOutlet weak var wamValueLabel: UILabel!
    
    @IBOutlet weak var noUnitsStackView: UIStackView!
    @IBOutlet weak var welcomeAddUnitButton: UIButton!
    @IBOutlet weak var motivationalMessageLabel: UILabel!
    
    // summit ai
    @IBOutlet weak var aiTitle: UILabel!
    @IBOutlet weak var aiDescription: UILabel!
    @IBOutlet weak var summitAiActivityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var summitAiStackView: UIStackView!
    
    
    
    
    // MARK: - Actions
    @IBAction func addUnitButtonTapped(_ sender: Any) {
        // get planner storyboard
        let storyboard = UIStoryboard(name: "Planner", bundle: nil)
        
        // instantiate vc from storyboard, safely
        guard let destinationVC = storyboard.instantiateViewController(withIdentifier: "AddUnitViewController") as? AddUnitViewController else {
            print("An error occurred trying to navigate to AddUnitVC")
            return
        }
        // push AddUnitVC to stack
        self.navigationController?.pushViewController(destinationVC, animated: true)
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // set welcome
        let userFirstName = FirebaseController.shared.user?.firstName ?? "User"
        welcomeTextField.text = "Welcome, \(userFirstName)"
        
        // set stack view styles
        welcomeStackView.layer.cornerRadius = stackViewCornerRadius
        academicTrendStackView.layer.cornerRadius = stackViewCornerRadius
        academicTrendStackView.layer.borderWidth = stackViewBorderWidth
        welcomeAddUnitButton.layer.borderColor = UIColor.white.cgColor
        welcomeAddUnitButton.layer.borderWidth = 0.5
        welcomeAddUnitButton.layer.cornerRadius = 8
        
        // 1. Initial Data Load: Fetch all units once on load to ensure the UI is populated immediately.
        Task {
            do {
                let initialUnits = try await FirebaseController.shared.getAllUnits()
                await MainActor.run { processUnits(initialUnits) }
            } catch {
                // Assuming notFound error means no units yet.
                print("Initial load failed, or no units found: \(error)")
                // Pass an empty array to show the "no units" state
                await MainActor.run { processUnits([]) }
            }
        }
        
        // set motivational message
        setMotivationalMessage()
        
        // performAiInsight
        performAiInsight()
        
        // start unit listener
        FirebaseController.shared.startUnitsListener(listener: self)
        
        


        // Do any additional setup after loading the view.
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        let userDefaults = UserDefaults.standard
        
        applyPreferences(userDefaults: userDefaults)
    }
    
    // perform clean up on VC, avoid dupilication of listeners
    deinit {
        FirebaseController.shared.stopUnitsListener()
    }
     
    
    // MARK: - Delegate methods
    func onUnitsChanged(_ units: [Unit]) {
        // This is called by the listener *after* initial load or whenever data changes.
        // It's already running on a background thread from Firestore, so we wrap UI updates in MainActor.
        processUnits(units)
    }
    
    // MARK: - Helper methods
    
    /// Processes the unit data, calculates WAM/GPA, and updates the UI.
    func processUnits(_ units: [Unit]) {
        // check if there are any unit
        if units.isEmpty {
            gpaStackView.isHidden = true
            noUnitsStackView.isHidden = false
        } else {
            // calculate GPA and update UI - using loading VC so async task will load on time
            Task {
                do {
                    //let units = try await FirebaseController.shared.getAllUnits()
                    let wamString = calculateWAM(for: units)
                    let gpaString = calculateGPA(for: units)
                    // update UI
                    await MainActor.run {
                        wamValueLabel.text = wamString
                        gpaValueLabel.text = gpaString
                    }
                }
                
                gpaStackView.isHidden = false
                noUnitsStackView.isHidden = true
            }
        }
    }
    
    func applyPreferences(userDefaults: UserDefaults) {
        // 1. Check the Academic Progress Chart setting
        let showChart = userDefaults.bool(forKey: "showAcademicProgressChart")
        academicTrendStackView.isHidden = !showChart
        // 2. Check the Welcome Message setting
        let showWelcome = userDefaults.bool(forKey: "showWelcomeMessage")
        // Configure the welcome label based on the setting
        motivationalMessageLabel.isHidden = !showWelcome
    }
    
    func setMotivationalMessage() {
        // set message to loading
        motivationalMessageLabel.text = "✨ Loading motivational message..."
        Task {
            do {
                let response = try await FirebaseController.shared.generateMotivationalMessage()
                await MainActor.run {
                    print(String(describing: response))
                    motivationalMessageLabel.text = "✨ \(response)"
                }
            } catch {
                print("Error fetching motivational message: \(error)")
            }
        }
    }
    
    func performAiInsight() {
        // set loading on
        setLoading(true)
        Task {
            do {
                let aiInsight = try await FirebaseController.shared.generateInsight()
                
                // unwrap aiInsight and set title and description
                await MainActor.run {
                    let title = aiInsight.title
                    let message = aiInsight.message
                    
                    self.aiTitle.text = title
                    self.aiDescription.text = message
                    setLoading(false)
                }
                
            } catch {
                print("Error fetching ai insight: \(error)")
                setLoading(false)
            }
        }
    }
    
    func setLoading(_ state: Bool) {
        if state {
            summitAiActivityIndicator.startAnimating()
            summitAiStackView.isHidden = true
        } else {
            summitAiActivityIndicator.stopAnimating()
            summitAiStackView.isHidden = false
        }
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
