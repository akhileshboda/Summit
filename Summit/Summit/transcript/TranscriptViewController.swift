//
//  TranscriptViewController.swift
//  Summit
//
//  Created by Akhil Boda on 12/10/2025.
//

import UIKit

/**
 TO DO:
 - fix concurrency issue with rows trying to be drawn before groups[] is loaded
 - allow deletion of transcript units 
 */

// Conform to Hashable to allow usage as key in groups dictionary
struct SemesterKey: Hashable {
    let year: Int
    let semester: Semester
}

class TranscriptViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    // local variables
    var orderedKeys: [SemesterKey] = []
    var groups: [SemesterKey : [Unit]] = [:]
    let spinner = UIActivityIndicatorView(style: .medium)
    
    // outlets
    @IBOutlet weak var transcriptTableView: UITableView!
    @IBOutlet weak var emptyLabel: UILabel!
    
    // actions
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
        transcriptTableView.dataSource = self
        transcriptTableView.delegate = self
        
        
        // Keep row height fixed for units:
                transcriptTableView.rowHeight = 100
                transcriptTableView.estimatedRowHeight = 100
        
        
        // Put spinner into backgroundView so it sits centered nicely
                spinner.hidesWhenStopped = true
                transcriptTableView.backgroundView = spinner
        
        
        

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // perform refresh each time the screen loads
        // async fetch all units for user from Firestore
         loadUnits()
    }

    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    

    
    // MARK: - Grouping & ordering

        
    
    // MARK: - UITableViewDataSource

        func numberOfSections(in tableView: UITableView) -> Int {
            return orderedKeys.count
        }

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            // +1 for the semester header row
            let key = orderedKeys[section]
            return groups[key]?.count ?? 0
        }

        func tableView(_ tableView: UITableView,
                       cellForRowAt indexPath: IndexPath) -> UITableViewCell {

            let key = orderedKeys[indexPath.section]

            // do not allow table to draw units if it hasnt been populated yet
            guard let units = groups[key] else { return UITableViewCell() }
            
            let unit = units[indexPath.row]

            let cell = tableView.dequeueReusableCell(withIdentifier: "unitCell", for: indexPath) as! UnitTableViewCell
            cell.unitCodeLabel.text = unit.unitCode
            cell.unitNameLabel.text = unit.unitName
            cell.gradeLabel.text = unit.mark ?? "In progress"
            cell.creditPointsLabel.text = String(unit.creditPoints) + " CP"
            
            return cell
            
        }
    
    // Give each section header its title and year
    func tableView(_ tableView: UITableView,
                   viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        headerView.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label

        let yearLabel = UILabel()
        yearLabel.translatesAutoresizingMaskIntoConstraints = false
        yearLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        yearLabel.textColor = .secondaryLabel

        let key = orderedKeys[section]
        titleLabel.text = key.semester.rawValue
        yearLabel.text = "\(key.year)"

        headerView.addSubview(titleLabel)
        headerView.addSubview(yearLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            yearLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            yearLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])

        return headerView
    }

        // MARK: - UITableViewDelegate (optional spacing between semesters)

        func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { 16 }
        func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { UIView() }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    // Fixed height for the header
    func tableView(_ tableView: UITableView,
                   heightForHeaderInSection section: Int) -> CGFloat {
        return 44
    }
    
    // Allow swipe-to-delete on all transcript rows
    func tableView(_ tableView: UITableView,
                   canEditRowAt indexPath: IndexPath) -> Bool {
        let key = orderedKeys[indexPath.section]
        return groups[key]?[indexPath.row] != nil
    }

    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {

        guard editingStyle == .delete else { return }

        let key = orderedKeys[indexPath.section]
        guard
            let unitsInSection = groups[key],
            indexPath.row < unitsInSection.count
        else { return }

        let unit = unitsInSection[indexPath.row]
        let unitName = unit.unitName
        let unitID = unit.derivedDocID   // adjust if your property is optional / named differently

        // Confirm with user
        let alert = UIAlertController(
            title: "Confirm Deletion",
            message: "Are you sure you want to delete:\n\(unitName)\n\nIt will also be deleted from your transcript and cannot be undone.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))

        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            Task {
                do {
                    // 1. Delete from Firestore
                    try await FirebaseController.shared.deleteUnit(unitID: unitID)

                    // 2. Update local model + UI on main thread
                    await MainActor.run {
                        // Remove from section array
                        var updatedUnits = self.groups[key] ?? []
                        updatedUnits.remove(at: indexPath.row)

                        if updatedUnits.isEmpty {
                            // Remove entire section
                            self.groups.removeValue(forKey: key)

                            if let sectionIndex = self.orderedKeys.firstIndex(of: key) {
                                self.orderedKeys.remove(at: sectionIndex)
                                tableView.deleteSections(IndexSet(integer: sectionIndex), with: .automatic)
                            } else {
                                tableView.reloadData()
                            }
                        } else {
                            // Keep section, just update rows
                            self.groups[key] = updatedUnits
                            tableView.deleteRows(at: [indexPath], with: .automatic)
                        }

                        // If no sections left, show empty state
                        if self.orderedKeys.isEmpty {
                            self.showContentOrEmpty(hasData: false)
                        }
                    }
                } catch {
                    await MainActor.run {
                        let errorAlert = UIAlertController(
                            title: "Error",
                            message: "Couldn’t delete that unit. Please try again.\n\n(\(error.localizedDescription))",
                            preferredStyle: .alert
                        )
                        errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                        self.present(errorAlert, animated: true)
                    }
                }
            }
        })

        present(alert, animated: true)
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

    
    // MARK: - Helper methods
    // Method to control spinning indicator
    func setLoading(_ isLoading: Bool) {
        if isLoading {
            transcriptTableView.isHidden = false       // keep table visible to show its backgroundView
            transcriptTableView.backgroundView = spinner
            emptyLabel.isHidden = true
            spinner.startAnimating()
            transcriptTableView.isScrollEnabled = false
        } else {
            spinner.stopAnimating()
            transcriptTableView.backgroundView = nil   // remove spinner holder
            transcriptTableView.isScrollEnabled = true
        }
    }
    
    // load units, using FirebaseController
    func loadUnits() {
        
        // set loading spinner on using UI Thread
        setLoading(true)
        
        // wrap throwable call in do catch
        Task {
            do {
                
                // get all units from Firestore
                let units: [Unit] = try await FirebaseController.shared.getAllUnits()
                
                // perform UI updates
                await MainActor.run {
                    applyOrderingAndBuildSections(units)
                    showContentOrEmpty(hasData: !units.isEmpty)
                    transcriptTableView.reloadData()
                    setLoading(false)
                }
            } catch {
                print("An error occurred trying to load the units: \(error.localizedDescription)")
                await MainActor.run {
                    self.showContentOrEmpty(hasData: false, message: "Couldn’t load transcript.")
                    self.setLoading(false)
                }
            }
            
        }
    }
        
    func showContentOrEmpty(hasData: Bool, message: String = "No units to show yet.") {
        transcriptTableView.isHidden = !hasData
        emptyLabel.text = message
        emptyLabel.isHidden = hasData
    }
    
    private func applyOrderingAndBuildSections(_ units: [Unit]) {
        groups = [:] // CLEAR previous dictionary - avoid duplicates
        orderedKeys = [] // CLEAR previous array - avoid duplicates
        
        // Sort overall: oldest → newest by (year, semester order)
        let sorted = units.sorted {
            if $0.year != $1.year { return $0.year < $1.year }
            return $0.semester.order < $1.semester.order  // Summer → S1 → Winter → S2
        }

        // Group by semester - use explicit iteration instead of Dictionary(grouping:)
        for unit in sorted {
            let key = SemesterKey(year: unit.year, semester: unit.semester)
            if groups[key] == nil {
                groups[key] = []
            }
            groups[key]?.append(unit)
        }
        
        // Group by semester
        //groups = Dictionary(grouping: sorted) { SemesterKey(year: $0.year, semester: $0.semester) }

        // Order sections by (year, semester order)
        orderedKeys = groups.keys.sorted {
            if $0.year != $1.year { return $0.year < $1.year }
            return $0.semester.order < $1.semester.order
        }
    }
    
}
