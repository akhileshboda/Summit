//
//  AcademicResourcesViewController.swift
//  Summit
//
//  Created by Akhil Boda on 6/10/2025.
//

import UIKit
import SafariServices

struct AcademicResource {
    let title: String
    let caption: String
    let icon: String
    let urlString: String
}

class AcademicResourcesViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

        let resources: [AcademicResource] = [
            AcademicResource(title: "Academic Support", caption: "Learning resources and tutroing", icon: "questionmark.circle" ,urlString: "https://www.monash.edu/get-started/study-tips/academic-support"),
            AcademicResource(title: "Student Wellbeing", caption: "Link to manage your Firebase project.", icon: "heart", urlString: "https://www.monash.edu/wellbeing-hub"),
            AcademicResource(title: "Career Services", caption: "Deep dive into the Charts framework.", icon: "briefcase", urlString: "https://www.monash.edu/students/careers")
        ]
    
    @IBOutlet weak var resourceTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        resourceTableView.dataSource = self
        resourceTableView.delegate = self
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return resources.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "resourceCell", for: indexPath) as! AcademicResourcesCellTableViewCell
        cell.resourceIconImageView.image = UIImage(systemName: resources[indexPath.row].icon)
        cell.resourceTitleLabel.text = resources[indexPath.row].title
        cell.resourceCaptionLabel.text = resources[indexPath.row].caption
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
     tableView.deselectRow(at: indexPath, animated: true)
             
             let selectedResource = resources[indexPath.row]
             
             // 2. Validate and clean the URL string
             guard let url = URL(string: selectedResource.urlString) else {
                 print("Error: Invalid URL string for resource: \(selectedResource.title)")
                 // Optionally, show an alert to the user here
                 return
             }
             
             // 3. Create the Safari View Controller
             // SFSafariViewController is the modern, preferred way to show web content.
             let safariVC = SFSafariViewController(url: url)
             
             // 4. (Optional) Customize the appearance
             // safariVC.preferredControlTintColor = .systemTeal
             
             // 5. Present the Safari View Controller
             present(safariVC, animated: true)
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
