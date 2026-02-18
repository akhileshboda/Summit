//
//  YoutubeTableViewController.swift
//  Summit
//
//  Created by Akhil Boda on 9/11/2025.
//

import UIKit
import SafariServices

struct YouTubeVideo {
    let videoId: String
    let title: String
    let description: String
    let thumbnailURL: URL?
}

struct UnitLite: Codable{
    let code: String      // e.g. "FIT3178"
    let name: String      // e.g. "iOS Application Development"
    let mark: String?    // optional: use to see weak / strong areas
}


class YoutubeTableViewController: UITableViewController, UISearchResultsUpdating {
    
    
private enum Section: Int, CaseIterable {
       case recommended = 0
       case searchResults = 1
   }
   
   // Data
   private var recommendedVideos: [YouTubeVideo] = []
   private var searchResults: [YouTubeVideo] = []
   
   // Services
   private let youtubeService = YouTubeService.shared
   private let firebaseController = FirebaseController.shared
   
   // Search
   private lazy var searchController: UISearchController = {
       let sc = UISearchController(searchResultsController: nil)
       sc.searchResultsUpdater = self
       sc.obscuresBackgroundDuringPresentation = false
       sc.searchBar.placeholder = "Search for help videos..."
       return sc
   }()
   
   private var isSearching: Bool {
       guard let text = searchController.searchBar.text else { return false }
       return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
   }
    
    let activityIndicator = UIActivityIndicatorView(style: .medium)
   
   override func viewDidLoad() {
       super.viewDidLoad()
       setupTableView()
       setupSearch()
       setupRefreshControl()
       
       loadRecommendedVideos()
       
       
   }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return Section.allCases.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        guard let sec = Section(rawValue: section) else { return 0 }
                
        switch sec {
        case .recommended:
            return max(recommendedVideos.count, 0) // 
        case .searchResults:
            return searchResults.count
        }
    }
    
    override func tableView(_ tableView: UITableView,
                                titleForHeaderInSection section: Int) -> String? {
        guard let sec = Section(rawValue: section) else { return nil }
        
        switch sec {
        case .recommended:
            return "Recommended for You"
        case .searchResults:
            return searchResults.isEmpty ? nil : "Search Results"
        }
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "VideoCell", for: indexPath)
        cell.accessoryType = .disclosureIndicator
        
        guard let sec = Section(rawValue: indexPath.section) else { return cell }
        
        switch sec {
        case .recommended:
            if recommendedVideos.isEmpty {
                cell.textLabel?.text = "No recommendations yet."
                cell.detailTextLabel?.text = nil
                cell.selectionStyle = .none
            } else {
                let video = recommendedVideos[indexPath.row]
                cell.textLabel?.text = video.title
                cell.detailTextLabel?.text = nil
                cell.selectionStyle = .default
            }
            
        case .searchResults:
            let video = searchResults[indexPath.row]
            cell.textLabel?.text = video.title
            cell.detailTextLabel?.text = nil
            cell.selectionStyle = .default
        }
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView,
                               didSelectRowAt indexPath: IndexPath) {
           guard let sec = Section(rawValue: indexPath.section) else { return }
           
           let video: YouTubeVideo?
           
           switch sec {
           case .recommended:
               video = recommendedVideos.isEmpty ? nil : recommendedVideos[indexPath.row]
           case .searchResults:
               video = searchResults[indexPath.row]
           }
           
           tableView.deselectRow(at: indexPath, animated: true)
           
           guard let selected = video else { return }
           openVideo(selected.videoId)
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
    
    
    func updateSearchResults(for searchController: UISearchController) {
        let text = searchController.searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        guard text.count >= 3 else {
            searchResults = []
            tableView.reloadSections(
                IndexSet(integer: Section.searchResults.rawValue),
                with: .automatic
            )
            return
        }
        
        Task {
            do {
                let videos = try await youtubeService.searchVideos(query: text, maxResults: 10)
                searchResults = videos
            } catch {
                searchResults = []
            }
            
            tableView.reloadSections(
                IndexSet(integer: Section.searchResults.rawValue),
                with: .automatic
            )
        }
    }

    func showLoading() {
        activityIndicator.startAnimating()
        activityIndicator.hidesWhenStopped = true
        
        self.tableView.backgroundView = activityIndicator
    }
    
    func hideLoading() {
        activityIndicator.stopAnimating()
        self.tableView.backgroundView = nil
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

private extension YoutubeTableViewController {
    
    func setupTableView() {
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "VideoCell")
        tableView.rowHeight = 80
    }
    
    func setupSearch() {
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }
    
    func setupRefreshControl() {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        refreshControl = rc
    }
    
    @objc func didPullToRefresh() {
        loadRecommendedVideos()
    }
    
    func loadRecommendedVideos() {
        // tied to when user pulls table down.
        refreshControl?.beginRefreshing()
        
        // set background view as spinner
        showLoading()
          
        Task {
            // map transcript lite
            let transcriptLite: [UnitLite] = try await firebaseController.getAllUnits().map { unit in
                UnitLite(code: unit.unitCode, name: unit.unitName, mark: unit.mark)
            }
            do {
                let queries = try await firebaseController.fetchRecommendedVideoQueries(
                    transcript: transcriptLite
                )
                
                guard let query = queries.first else {
                    recommendedVideos = []
                    finishRecommendedReload()
                    return
                }
                
                let videos = try await youtubeService.searchVideos(query: query, maxResults: 5)
                recommendedVideos = videos
                
                await MainActor.run {
                    finishRecommendedReload()
                    hideLoading()
                }
            } catch {
                // log / handle as needed
                recommendedVideos = []
            }
            

        }
        
    }
    
    func finishRecommendedReload() {
        refreshControl?.endRefreshing()
        tableView.reloadSections(
            IndexSet(integer: Section.recommended.rawValue),
            with: .automatic
        )
    }
    
    private func openVideo(_ videoId: String) {
        if let appURL = URL(string: "youtube://\(videoId)"),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
            return
        }
        
        if let webURL = URL(string: "https://www.youtube.com/watch?v=\(videoId)") {
            let safariVC = SFSafariViewController(url: webURL)
            present(safariVC, animated: true)
        }
    }
    
}





