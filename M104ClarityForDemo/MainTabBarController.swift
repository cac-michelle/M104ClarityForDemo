//
//  MainTabBarController.swift
//  M104ClarityForDemo
//
//  Created for demo purposes - Main tab bar controller with 5 tabs
//

import UIKit

class MainTabBarController: UITabBarController {
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }
    
    // MARK: - Setup Methods
    private func setupTabBar() {
        // Tab bar appearance
        tabBar.backgroundColor = UIColor.systemBackground
        tabBar.tintColor = UIColor.systemBlue
        tabBar.unselectedItemTintColor = UIColor.systemGray
        
        // Tab bar shadow/divider
        if #available(iOS 13.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.systemBackground
            appearance.shadowColor = UIColor.systemGray4
            
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
    }
    
    private func setupViewControllers() {
        let viewControllers = [
            createJobMainTab(),
            createSearchTab(),
            createSavedJobsTab(),
            createProfileTab(),
            createSettingsTab()
        ]
        
        self.viewControllers = viewControllers
    }
    
    // MARK: - Tab Creation Methods
    
    /// Tab 1 - Jobs (JobMainViewController)
    private func createJobMainTab() -> UINavigationController {
        let jobMainVC = JobMainViewController(nibName: "JobMainViewController", bundle: nil)
        let navController = UINavigationController(rootViewController: jobMainVC)
        
        navController.tabBarItem = UITabBarItem(
            title: "Jobs",
            image: UIImage(systemName: "briefcase"),
            selectedImage: UIImage(systemName: "briefcase.fill")
        )
        navController.tabBarItem.tag = 0
        
        return navController
    }
    
    /// Tab 2 - Search
    private func createSearchTab() -> UINavigationController {
        let searchVC = SearchViewController()
        let navController = UINavigationController(rootViewController: searchVC)
        
        navController.tabBarItem = UITabBarItem(
            title: "Search",
            image: UIImage(systemName: "magnifyingglass"),
            selectedImage: UIImage(systemName: "magnifyingglass")
        )
        navController.tabBarItem.tag = 1
        
        return navController
    }
    
    /// Tab 3 - Saved
    private func createSavedJobsTab() -> UINavigationController {
        let savedJobsVC = SavedJobsViewController()
        let navController = UINavigationController(rootViewController: savedJobsVC)
        
        navController.tabBarItem = UITabBarItem(
            title: "Saved",
            image: UIImage(systemName: "heart"),
            selectedImage: UIImage(systemName: "heart.fill")
        )
        navController.tabBarItem.tag = 2
        
        return navController
    }
    
    /// Tab 4 - Profile
    private func createProfileTab() -> UINavigationController {
        let profileVC = ProfileViewController()
        let navController = UINavigationController(rootViewController: profileVC)
        
        navController.tabBarItem = UITabBarItem(
            title: "Profile",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
        navController.tabBarItem.tag = 3
        
        return navController
    }
    
    /// Tab 5 - Settings
    private func createSettingsTab() -> UINavigationController {
        let settingsVC = SettingsViewController()
        let navController = UINavigationController(rootViewController: settingsVC)
        
        navController.tabBarItem = UITabBarItem(
            title: "Settings",
            image: UIImage(systemName: "gearshape"),
            selectedImage: UIImage(systemName: "gearshape.fill")
        )
        navController.tabBarItem.tag = 4
        
        return navController
    }
}

// MARK: - Placeholder View Controllers

/// Search Page
class SearchViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Search"
        view.backgroundColor = UIColor.systemBackground
        
        let label = UILabel()
        label.text = "Search feature\nComing soon"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.systemGray
        
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

/// Saved Jobs Page
class SavedJobsViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Saved"
        view.backgroundColor = UIColor.systemBackground
        
        let label = UILabel()
        label.text = "Your saved jobs\nComing soon"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.systemGray
        
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

/// Profile Page
class ProfileViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Profile"
        view.backgroundColor = UIColor.systemBackground
        
        let label = UILabel()
        label.text = "Profile settings\nComing soon"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.systemGray
        
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

/// Settings Page
class SettingsViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Settings"
        view.backgroundColor = UIColor.systemBackground
        
        let label = UILabel()
        label.text = "App settings\nComing soon"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.systemGray
        
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}
