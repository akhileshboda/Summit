//
//  LoadingViewController.swift
//  Summit
//
//  Created by Akhil Boda on 7/11/2025.
//

import UIKit

// Loading vc to allow for Firebase setUser to complete async
class LoadingViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        // perform Task to setUser
        Task {
            do {
                // perform set user
                try await FirebaseController.shared.setUser()
                
                // perform segue once set user is completed
                performSegue(withIdentifier: "showTabBarController", sender: nil)
                
            } catch {
                // Catch any errors
                print("Error setting user: \(error)")
            }
        }

        // Do any additional setup after loading the view.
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
