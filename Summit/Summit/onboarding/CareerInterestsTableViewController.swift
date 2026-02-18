//
//  CareerInterestsTableViewController.swift
//  Summit
//
//  Created by Akhil Boda on 3/11/2025.
//

import UIKit

protocol CareerInterestsPickerDelegate: AnyObject {
    func careerInterestsPicker(_ picker: UIViewController, didPick interests: [String])
}

// MARK: - Constants
let maxSelections = 3
// The minimum time in seconds the user must pause typing before a search is executed
let delayInterval: TimeInterval = 0.7

class CareerInterestsTableViewController: UITableViewController, UISearchResultsUpdating {
    
    
    // MARK: - Local variables
    // CareerGoalsVC to register itself as delegate
    weak var delegate: CareerInterestsPickerDelegate?
    // Timer to delay the search query
    var searchTimer: Timer?
    
    // From AI
    var results: [String] = []
    // current selections
    var selected = Set<String>()
    
    // init searchController
    let searchController = UISearchController(searchResultsController: nil)

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Show option for user to close career interests modal
        self.sheetPresentationController?.prefersGrabberVisible = true
        
        // Add done button to navbar
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneTapped))
        
        tableView.allowsMultipleSelection = true
        
        configureSearch()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // set tableview background to message
        setTableViewBackgroundEmpty()
    }
    
    // using objc runtime env
    @objc func doneTapped() {
        searchController.isActive = false
        
        // Send the final selected array back to the delegate
        delegate?.careerInterestsPicker(self, didPick: Array(selected))
        
        // Dismiss the current modal view controller
        self.dismiss(animated: true, completion: nil)
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return results.count
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "interestCell", for: indexPath)
                let label = results[indexPath.row]
                cell.textLabel?.text = label
                cell.textLabel?.font = .preferredFont(forTextStyle: .body)
                cell.accessoryType = selected.contains(label) ? .checkmark : .none
                return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let label = results[indexPath.row]
        if selected.count >= maxSelections && !selected.contains(label) {
            // Hit the cap: revert
            tableView.deselectRow(at: indexPath, animated: true)
            UISelectionFeedbackGenerator().selectionChanged()
            return
        }
        selected.insert(label)
        tableView.cellForRow(at: indexPath)?.accessoryType = .checkmark
        
        // Gentle tap feedback for successful selection
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
            
    }
    
    override func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        let label = results[indexPath.row]
        selected.remove(label)
        tableView.cellForRow(at: indexPath)?.accessoryType = .none
        
        // Gentle tap feedback for deselection
       UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    
    override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let label = results[indexPath.row]
        cell.accessoryType = selected.contains(label) ? .checkmark : .none
    }

    

    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */

    
    // MARK: - Search
    func configureSearch() {
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search career interests"
        searchController.searchResultsUpdater = self
        self.navigationItem.searchController = searchController
        definesPresentationContext = true
    }
    
    
    func setLoading(_ loading: Bool) {
        if loading {
            let spinner = UIActivityIndicatorView(style: .medium)
            spinner.startAnimating()
            tableView.backgroundView = spinner
        } else {
            setTableViewBackgroundEmpty()
        }
    }
    
    func reapplyCheckmarks() {
        for (row, label) in results.enumerated() {
            let ip = IndexPath(row: row, section: 0)
            if selected.contains(label) {
                tableView.selectRow(at: ip, animated: false, scrollPosition: .none)
                tableView.cellForRow(at: ip)?.accessoryType = .checkmark
            } else {
                tableView.deselectRow(at: ip, animated: false)
                tableView.cellForRow(at: ip)?.accessoryType = .none
            }
        }
    }
    
    func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text ?? ""
        
        // Invalidate any existing timer to cancel the previous scheduled search
        searchTimer?.invalidate()
            
        // Only proceed if the search text is not empty
        guard !searchText.isEmpty else {
            // clear results from tavble
            results = []
            
            // set tableview as empty
            setTableViewBackgroundEmpty()
            
            self.tableView.reloadData()
            // return form here and do not perform AI query
            return
        }
        
        // Start a new timer that will fire after the delayInterval
        // The selector calls the function that contains your AI query.
        // using objective c runtime because Timer belongs to ObjC
        searchTimer = Timer.scheduledTimer(
            timeInterval: delayInterval,
            target: self,
            selector: #selector(performDelayedSearch),
            userInfo: searchText, // Pass the search text as context
            repeats: false // The timer fires only once
        )
        
        
    }
    
    @objc func performDelayedSearch(timer: Timer) {
        // second layer of safety, done earlier also prior to this func call
        guard let query = timer.userInfo as? String else { return }
        
        Task { await queryAI(for: query) }
    }
    
    func queryAI(for text: String) async {
        print("Querying AI for: \(text)")
        // able background = spinner/label
        await MainActor.run { setLoading(true) }
    
        do {
            let suggestedInterests = try await FirebaseController.shared.fetchSuggestedInterests(query: text)
            await MainActor.run {
                self.results = suggestedInterests
                self.tableView.reloadData()
                self.reapplyCheckmarks()
            }
        } catch {
            // Handle errors performing external call
            print("An error occurred in fetching suggested results from Gemini: \(error)")
        }
        
        // set loading back to false
        await MainActor.run { self.setLoading(false) }
        
    }
    
    func setTableViewBackgroundEmpty() {
        tableView.backgroundView = nil
        let label = UILabel()
        if selected.isEmpty {
            label.text = "Results appear as you type."
            
        } else {
            label.text = "Interests selected:\n\(selected.joined(separator: ", "))"
        }
        
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        tableView.backgroundView = label
    }
     /*
     // MARK: - Navigation

     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

     }
    */

}
