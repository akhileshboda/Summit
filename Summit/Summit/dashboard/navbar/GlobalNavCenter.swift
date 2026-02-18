// GlobalNavActions.swift
import UIKit
// constants
let SETTINGS = ["SettingsViewController", "Settings"]
let RESOURCES = ["AcademicResourcesViewController", "Resources"]
let ABOUT = ["AboutViewController", "About"]

enum GlobalAction {
    case menu, youtube
}

final class GlobalNavCenter {
    static let shared = GlobalNavCenter()

    func presentMenu(from vc: UIViewController, anchor: UIBarButtonItem?) {
        let alert = UIAlertController(title: "Menu", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Settings", style: .default) {action in
            self.navigateTo(from: vc, destination: SETTINGS)
        })
        alert.addAction(UIAlertAction(title: "Resources", style: .default) {action in
            self.navigateTo(from: vc, destination: RESOURCES)
        })
        alert.addAction(UIAlertAction(title: "About", style: .default) {action in
            self.navigateTo(from: vc, destination: ABOUT)
        })
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { action in
            Task {
                do {
                    // FBController handles signout
                    try FirebaseController.shared.signOut()
                    // MainActor performs UI changes
                    await MainActor.run {
                        // take user back to landing page
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let destinationVC:UIViewController = storyboard.instantiateViewController(withIdentifier: "InitialNavController")
                        destinationVC.modalPresentationStyle = .fullScreen
                        vc.present(destinationVC, animated: true)
                    }
                    print("Signed out successfully")
                } catch {
                    print("Error signing out: \(error)")
                }
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let p = alert.popoverPresentationController, let anchor = anchor { p.barButtonItem = anchor }
        vc.present(alert, animated: true)
    }
    
    func navigateTo(from vc: UIViewController, destination: [String]) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destinationVC:UIViewController = storyboard.instantiateViewController(withIdentifier: destination[0])
        destinationVC.title = destination[1]
        
        
        // Try to push onto navigation stack
        if let navController = findNavigationController(from: vc) {
            destinationVC.hidesBottomBarWhenPushed = true
            navController.pushViewController(destinationVC, animated: true)
            
        } else {
            // Fallback: present modally with its own nav controller
            let navController = UINavigationController(rootViewController: destinationVC)
            navController.modalPresentationStyle = .fullScreen
            vc.present(navController, animated: true)
        }
         
    }
    
    func findNavigationController(from vc: UIViewController) -> UINavigationController? {
            // Check if vc itself is a nav controller
            if let navController = vc as? UINavigationController {
                return navController
            }
            
            // Check if vc is embedded in a nav controller
            if let navController = vc.navigationController {
                return navController
            }
            
            // Check if vc is presenting from a nav controller
            if let presentingVC = vc.presentingViewController {
                return findNavigationController(from: presentingVC)
            }
            
            // Check children (for container VCs like tab bar)
            for child in vc.children {
                if let navController = findNavigationController(from: child) {
                    return navController
                }
            }
            
            return nil
        }
}

// Expose @IBAction selectors ONCE for First Responder wiring
extension UIViewController {
    @IBAction func showMenuNavItem(_ sender: Any?) {
        GlobalNavCenter.shared.presentMenu(from: self, anchor: sender as? UIBarButtonItem)
    }
    
    @IBAction func showYoutubeViewController(_ sender: Any?) {
        let destination = ["YoutubeTableViewController", "Youtube Suggestions"]
        GlobalNavCenter.shared.navigateTo(from: self, destination: destination)
        
        // instantiate
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destinationVC = storyboard.instantiateViewController(withIdentifier: "YoutubeTableViewController") as! YoutubeTableViewController
        destinationVC.title = "YouTube Suggestions"
        
        // push onto current nav stack
        self.navigationController?.pushViewController(destinationVC, animated: true)
    }
}
