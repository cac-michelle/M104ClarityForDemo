//
//  JobMainViewController.swift
//  MVP Demo
//
//  Simplified version for external demo
//

import UIKit

// Helper to access current status bar height
private var StatusBarHeight: CGFloat { JobMainViewController.currentStatusBarHeight }

// MARK: - Data Models
struct JobItem {
    let id: String
    let title: String
    let companyName: String
    let location: String
    let salary: String
    let isBookmarked: Bool
    let isUrgent: Bool
    let tags: [String]
}

struct BannerItem {
    let id: String
    let imageURL: String?
    let title: String
    let subtitle: String?
}

struct CategoryItem {
    let name: String
    let icon: String?
}

// MARK: - Layout Types
enum JobMainLayoutType: Int, CaseIterable {
    case categories = 0
    case segmentControl
    case jobList
}

enum JobFilterType: Int, CaseIterable {
    case recommended = 0
    case latest
    case highResponse
    
    var title: String {
        switch self {
        case .recommended: return "Recommended"
        case .latest: return "Latest"
        case .highResponse: return "High Response"
        }
    }
}

enum AIJobBotStatus {
    case banner
    case button
}

// MARK: - Main View Controller
class JobMainViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var jobBotSmallButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var searchBtnBGBlurView: UIVisualEffectView!
    @IBOutlet weak var toTopButton: UIButton!
    @IBOutlet weak var jobBotView: UIView!
    @IBOutlet weak var jobBotHeightConstraint: NSLayoutConstraint!
    
    // MARK: - Custom Navigation View Properties
    private let customNavigationView = UIView()
    private let bannerView = BannerView()
    private let pageControl = UIPageControl()
    private var customNavigationViewHeightConstraint: NSLayoutConstraint!
    private var customNavigationViewTopConstraint: NSLayoutConstraint!
    private var bannerTopConstraint: NSLayoutConstraint?
    private var bannerLeadingConstraint: NSLayoutConstraint?
    private var bannerTrailingConstraint: NSLayoutConstraint?
    private var bannerBottomConstraint: NSLayoutConstraint?
    private var sectionHeaderBigMode = true
    private let customNaivgationViewHeight: CGFloat = StatusBarHeight + 40
    private var goldBannerSmallModeLimit: Int = 8 // RemoteConfig fallback value
    private let goldBannerBigModeLimit: Int = 5   // Default revert threshold
    
    // MARK: - Properties
    private var currentFilterType: JobFilterType = .recommended
    private var jobItems: [JobItem] = []
    private var bannerItems: [BannerItem] = []
    private var categoryItems: [CategoryItem] = []
    private var isLoading = false
    private var aiJobBotStatus: AIJobBotStatus = .banner
    private let navigationFloatMax: CGFloat = 0
    
    // MARK: - Pagination Properties
    private let itemsPerPage = 20
    private var currentPage = 1
    private var hasMorePages = true
    
    // MARK: - Constants
    private let kDefaultCellID = "DefaultCell"
    private let kJobCellID = "JobItemCell"
    private let kCategoryCellID = "CategoryCell"
    private let kSegmentCellID = "SegmentCell"
    private let kNoResultCellID = "NoResultCell"
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCustomNavigationView() // New
        setupTableView()
        setupMockData()
        getGoldBannerModeLimit()
        // setupSearchButton() // This is now part of the custom navigation view
        addScrollToTopButton()
        setUINavigationViewWithGolderBanner() // New: Set initial state
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
}

// MARK: - Private Methods: UI Setup
private extension JobMainViewController {
    // Attach search views into the custom navigation view and set layout
    func attachSearchViewsToCustomNavigation() {
        // Detach from previous superviews and reattach
        if searchBtnBGBlurView.superview !== customNavigationView {
            searchBtnBGBlurView.removeFromSuperview()
            customNavigationView.addSubview(searchBtnBGBlurView)
        }
        if searchButton.superview !== customNavigationView {
            searchButton.removeFromSuperview()
            customNavigationView.addSubview(searchButton)
        }

        // Enable interactions
        searchButton.addTarget(self, action: #selector(searchButtonTapped), for: .touchUpInside)
        if searchBtnBGBlurView.gestureRecognizers?.isEmpty ?? true {
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(searchButtonTapped))
            searchBtnBGBlurView.addGestureRecognizer(tapGesture)
        }

        // Layout
        searchBtnBGBlurView.translatesAutoresizingMaskIntoConstraints = false
        searchButton.translatesAutoresizingMaskIntoConstraints = false

        // Remove any existing constraints tied to other hierarchies implicitly by reparenting
        NSLayoutConstraint.activate([
            searchBtnBGBlurView.topAnchor.constraint(equalTo: customNavigationView.topAnchor, constant: StatusBarHeight + 8),
            searchBtnBGBlurView.leadingAnchor.constraint(equalTo: customNavigationView.leadingAnchor, constant: 16),
            searchBtnBGBlurView.trailingAnchor.constraint(equalTo: customNavigationView.trailingAnchor, constant: -16),
            searchBtnBGBlurView.heightAnchor.constraint(equalToConstant: 44),

            searchButton.topAnchor.constraint(equalTo: searchBtnBGBlurView.topAnchor),
            searchButton.leadingAnchor.constraint(equalTo: searchBtnBGBlurView.leadingAnchor),
            searchButton.trailingAnchor.constraint(equalTo: searchBtnBGBlurView.trailingAnchor),
            searchButton.bottomAnchor.constraint(equalTo: searchBtnBGBlurView.bottomAnchor)
        ])
    }
    // Compute status bar height safely for iOS 13+
    static var currentStatusBarHeight: CGFloat {
        if let windowScene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
           let height = windowScene.statusBarManager?.statusBarFrame.height {
            return height
        }
        return 0
    }
    
    func setupUI() {
        view.backgroundColor = UIColor.systemGroupedBackground
        title = "Jobs"
    }
    
    func setupCustomNavigationView() {
        // Add custom navigation view
        customNavigationView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customNavigationView)

        // Banner View (moved out of table cell) — added/removed in setUINavigationViewWithGolderBanner
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        bannerView.isUserInteractionEnabled = true
        bannerView.onPageChanged = { [weak self] page in
            self?.pageControl.currentPage = page
        }
        // Add tap gesture to banner
        let bannerTapGesture = UITapGestureRecognizer(target: self, action: #selector(bannerTapped))
        bannerView.addGestureRecognizer(bannerTapGesture)
        
        // Move search views into custom nav container to float over banner
        attachSearchViewsToCustomNavigation()

        // Activate constraints
        let bannerHeight = view.bounds.width * (100/375) // Aspect ratio from image
        customNavigationViewHeightConstraint = customNavigationView.heightAnchor.constraint(equalToConstant: bannerHeight)
        
        customNavigationViewTopConstraint = customNavigationView.topAnchor.constraint(equalTo: view.topAnchor)
        NSLayoutConstraint.activate([
            customNavigationViewTopConstraint,
            customNavigationView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            customNavigationView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            customNavigationViewHeightConstraint,
        ])
    }
    
    /// Simplified original logic for showing a "gold" banner in the custom navigation area
    func setUINavigationViewWithGolderBanner() {
        // Compute a taller banner height: image ratio ~193/375 plus 20 padding
        let desiredBannerHeight = (view.bounds.width * (193.0/375.0)) + 20.0
        // customNavigationView contains the status bar area; include it so banner net height equals desiredBannerHeight
        let adHeight = StatusBarHeight + desiredBannerHeight

        if sectionHeaderBigMode {
            customNavigationViewHeightConstraint.constant = adHeight
            customNavigationView.backgroundColor = .clear

            // Remove shadow
            customNavigationView.layer.shadowOpacity = 0

            // Show banner view
            if bannerView.superview == nil {
                customNavigationView.addSubview(bannerView)
                bannerTopConstraint = bannerView.topAnchor.constraint(equalTo: customNavigationView.topAnchor, constant: StatusBarHeight)
                bannerLeadingConstraint = bannerView.leadingAnchor.constraint(equalTo: customNavigationView.leadingAnchor)
                bannerTrailingConstraint = bannerView.trailingAnchor.constraint(equalTo: customNavigationView.trailingAnchor)
                bannerBottomConstraint = bannerView.bottomAnchor.constraint(equalTo: customNavigationView.bottomAnchor)
                NSLayoutConstraint.activate([
                    bannerTopConstraint!,
                    bannerLeadingConstraint!,
                    bannerTrailingConstraint!,
                    bannerBottomConstraint!
                ])
            } else {
                bannerTopConstraint?.constant = StatusBarHeight
            }
            bannerView.isHidden = false
            // Ensure search UI floats over the banner
            view.bringSubviewToFront(searchBtnBGBlurView)
            view.bringSubviewToFront(searchButton)
            // Push categories directly below banner content (exclude status bar height)
            let insetTop = adHeight - StatusBarHeight
            tableView.contentInset.top = insetTop
            tableView.scrollIndicatorInsets.top = insetTop
            // Controller-level page control (add + anchor at bottom)
            if pageControl.superview == nil {
                pageControl.translatesAutoresizingMaskIntoConstraints = false
                customNavigationView.addSubview(pageControl)
                NSLayoutConstraint.activate([
                    pageControl.leftAnchor.constraint(equalTo: customNavigationView.leftAnchor),
                    pageControl.rightAnchor.constraint(equalTo: customNavigationView.rightAnchor),
                    pageControl.bottomAnchor.constraint(equalTo: customNavigationView.bottomAnchor),
                    pageControl.heightAnchor.constraint(equalToConstant: 12.0)
                ])
            }
            pageControl.numberOfPages = bannerItems.count
            pageControl.currentPage = 0
            showAIJobBot(isShow: false)
        } else {
            customNavigationViewHeightConstraint.constant = customNaivgationViewHeight
            customNavigationView.backgroundColor = .systemBackground

            // Add a subtle shadow similar to the original
            customNavigationView.layer.shadowColor = UIColor.black.cgColor
            customNavigationView.layer.shadowOffset = CGSize(width: 0, height: 0.5)
            customNavigationView.layer.shadowOpacity = 0.2
            customNavigationView.layer.shadowRadius = 2

            // Remove banner view completely (mimic original add/remove)
            if bannerView.superview != nil {
                bannerView.removeFromSuperview()
            }
            // Deactivate and clear stored constraints
            [bannerTopConstraint, bannerLeadingConstraint, bannerTrailingConstraint, bannerBottomConstraint].forEach { $0?.isActive = false }
            bannerTopConstraint = nil
            bannerLeadingConstraint = nil
            bannerTrailingConstraint = nil
            bannerBottomConstraint = nil
            // Remove page control from nav (keep instance)
            pageControl.removeFromSuperview()
            showAIJobBot(isShow: true)
            // Keep search UI floating and align table below custom nav
            view.bringSubviewToFront(searchBtnBGBlurView)
            view.bringSubviewToFront(searchButton)
            tableView.contentInset.top = customNaivgationViewHeight
            tableView.scrollIndicatorInsets.top = customNaivgationViewHeight
        }

        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    func setupTableView() {
        // Adjust tableview to be under the custom navigation view
        tableView.contentInset.top = customNaivgationViewHeight
        tableView.scrollIndicatorInsets.top = customNaivgationViewHeight
        
        tableView.backgroundColor = UIColor.clear
        tableView.separatorStyle = .none
        tableView.estimatedRowHeight = 120
        tableView.rowHeight = UITableView.automaticDimension
        tableView.showsVerticalScrollIndicator = false
        
        // Register cells
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: kDefaultCellID)
        tableView.register(JobItemTableViewCell.self, forCellReuseIdentifier: kJobCellID)
        // Banner section moved out of table; no longer register BannerTableViewCell
        tableView.register(CategoryTableViewCell.self, forCellReuseIdentifier: kCategoryCellID)
        tableView.register(SegmentControlTableViewCell.self, forCellReuseIdentifier: kSegmentCellID)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: kNoResultCellID)
        
        tableView.delegate = self
        tableView.dataSource = self
    }
    
    private func addScrollToTopButton() {
        toTopButton.isHidden = true
        toTopButton.backgroundColor = UIColor.systemBlue
        toTopButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        toTopButton.layer.shadowColor = UIColor.lightGray.cgColor
        toTopButton.layer.shadowRadius = 4.0
        toTopButton.layer.shadowOpacity = 0.3
        toTopButton.layer.masksToBounds = false
        toTopButton.layer.cornerRadius = 22.0
        toTopButton.setImage(UIImage(systemName: "arrow.up.to.line")?.withTintColor(.white, renderingMode: .alwaysOriginal), for: .normal)
        toTopButton.addTarget(self, action: #selector(backToTop), for: .touchUpInside)
    }
    
    private func showAIJobBot(isShow: Bool) {
        if isShow {
            jobBotHeightConstraint.constant = 50
            jobBotView.isHidden = false
            jobBotSmallButton.isHidden = false
            configureAIJobBot()
            print("🤖 AI JobBot is now visible")
        } else {
            jobBotHeightConstraint.constant = 0
            jobBotView.isHidden = true
            jobBotSmallButton.isHidden = true
            print("🤖 AI JobBot is now hidden")
        }
    }
    
    private func configureAIJobBot() {
        switch aiJobBotStatus {
        case .banner:
            jobBotView.isHidden = false
            jobBotSmallButton.isHidden = true
        case .button:
            jobBotView.isHidden = true
            jobBotSmallButton.isHidden = false
        }
    }
}

// MARK: - Private Methods: Data & Actions
private extension JobMainViewController {
    func setupMockData() {
        // Mock banner data
        bannerItems = [
            BannerItem(id: "1", imageURL: nil, title: "Hot Job Picks", subtitle: "Explore now"),
            BannerItem(id: "2", imageURL: nil, title: "Fresh Graduates", subtitle: "Find your first job"),
            BannerItem(id: "3", imageURL: nil, title: "Remote Opportunities", subtitle: "Flexible work options")
        ]
        // Configure banner view with data
        bannerView.configure(with: bannerItems)
        // Sync controller-level page control's page count
        pageControl.numberOfPages = bannerItems.count
        
        // Mock category data
        categoryItems = [
            CategoryItem(name: "Software Engineer", icon: "💻"),
            CategoryItem(name: "Marketing", icon: "📱"),
            CategoryItem(name: "Sales", icon: "💼"),
            CategoryItem(name: "Designer", icon: "🎨"),
            CategoryItem(name: "Customer Support", icon: "📞"),
            CategoryItem(name: "Accounting & Finance", icon: "📊")
        ]
        
        // Load first page of job data
        loadJobData(page: 1, isLoadMore: false)
    }
    
    func loadJobData(page: Int, isLoadMore: Bool) {
        guard !isLoading else { return }
        isLoading = true
        
        // Simulate API delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.loadMockJobData(page: page, isLoadMore: isLoadMore)
        }
    }

    // Mimic fetching remote-config threshold for banner collapse
    func getGoldBannerModeLimit() {
        // In demo, use a sensible default; replace with RemoteConfig when available
        self.goldBannerSmallModeLimit = 8
    }
    
    private func loadMockJobData(page: Int, isLoadMore: Bool) {
        let jobTitles = [
            "iOS Developer", "Android Developer", "Flutter Developer", "React Native Engineer",
            "Frontend Engineer", "Backend Engineer", "Fullstack Engineer", "Node.js Developer",
            "UI/UX Designer", "Visual Designer", "Product Designer", "Web Designer",
            "Data Analyst", "Data Scientist", "AI Engineer", "Machine Learning Engineer",
            "Product Manager", "Project Manager", "Technical Manager", "Operations Manager",
            "DevOps Engineer", "System Administrator", "Security Engineer", "Network Engineer",
            "QA Engineer", "Test Engineer", "Automation QA Engineer", "Performance Tester",
            "Marketing Specialist", "Digital Marketing", "Social Media Manager", "SEO Specialist",
            "Sales Representative", "Account Manager", "Business Development", "Channel Development",
            "Finance Specialist", "Accountant", "Auditor", "Investment Analyst",
            "Human Resources", "Recruiter", "Learning & Development", "Compensation & Benefits",
            "Legal Specialist", "IP Specialist", "Compliance Officer", "Risk Control",
            "Customer Service", "Technical Support", "After-sales Service", "Customer Success Manager"
        ]
        
        let companies = [
            "TSMC", "MediaTek", "Foxconn", "Quanta Computer", "ASUS", "Acer", "Gigabyte", "MSI",
            "Chunghwa Telecom", "Taiwan Mobile", "FarEasTone", "Asia Pacific Telecom", "T-Star", "Pegatron", "Compal",
            "Wistron", "Inventec", "Qisda", "BenQ", "AU Optronics", "Innolux", "HannStar",
            "Novatek", "Realtek", "Global Unichip", "Winbond", "Himax", "Himax Display",
            "E.SUN Bank", "Cathay United Bank", "Taishin Bank", "CTBC Bank", "Fubon Financial", "First Financial", "Hua Nan Bank",
            "Shopee", "momo", "PChome", "Books.com.tw", "friDay", "Pcone",
            "104 Job Bank", "518 Job Bank", "1111 Job Bank", "yes123", "LinkedIn", "CakeResume",
            "Uber Taiwan", "Foodpanda", "Lalamove", "GoShare", "WeMo Scooter", "iRent",
            "China Airlines", "EVA Air", "Tigerair Taiwan", "Scoot", "STARLUX Airlines", "UNI Air",
            "Eslite", "FamilyMart", "7-11", "Hi-Life", "OK Mart", "Simple Mart"
        ]
        
        let locations = [
            "Taipei City", "New Taipei City", "Taoyuan City", "Taichung City", "Tainan City", "Kaohsiung City",
            "Hsinchu City", "Hsinchu County", "Miaoli County", "Changhua County", "Nantou County", "Yunlin County",
            "Chiayi City", "Chiayi County", "Pingtung County", "Yilan County", "Hualien County", "Taitung County"
        ]
        
        let salaryRanges = [
            "28K-35K", "30K-40K", "35K-45K", "40K-50K", "45K-55K", "50K-60K",
            "55K-65K", "60K-70K", "65K-75K", "70K-80K", "75K-85K", "80K-90K",
            "85K-95K", "90K-100K", "95K-110K", "100K-120K", "110K-130K", "120K-150K"
        ]
        
        let tagOptions = [
            ["Swift", "iOS", "Remote"], ["React", "JavaScript", "Flexible Hours"], ["Figma", "UI Design", "UX"],
            ["Python", "SQL", "Data Viz"], ["Product Planning", "Agile", "Cross-team"], ["Java", "Spring", "Microservices"],
            ["Node.js", "MongoDB", "Express"], ["Vue.js", "TypeScript", "Frontend"], ["Docker", "Kubernetes", "DevOps"],
            ["PostgreSQL", "DB Design", "Backend"], ["Adobe XD", "Prototyping", "Interaction"], ["GA", "Analytics", "SEO"],
            ["JIRA", "Scrum", "Agile"], ["AWS", "Cloud", "Architecture"], ["Git", "CI/CD", "Automation"],
            ["Linux", "SysAdmin", "Monitoring"], ["Security", "Pentest", "Infosec"], ["API Design", "REST", "GraphQL"],
            ["Machine Learning", "TensorFlow", "AI"], ["Blockchain", "Crypto", "Web3"]
        ]
        
        // Generate job data for current page
        let startIndex = (page - 1) * itemsPerPage
        var newJobs: [JobItem] = []
        
        for i in 0..<itemsPerPage {
            let jobIndex = startIndex + i
            
            // Stop generating if we reach 100 total items (5 pages)
            if jobIndex >= 100 {
                hasMorePages = false
                break
            }
            
            let title = jobTitles[jobIndex % jobTitles.count]
            let company = companies[jobIndex % companies.count]
            let location = locations[jobIndex % locations.count]
            let salary = salaryRanges[jobIndex % salaryRanges.count]
            let tags = tagOptions[jobIndex % tagOptions.count]
            let isBookmarked = (jobIndex % 7 == 0)
            let isUrgent = (jobIndex % 5 == 0)
            
            let job = JobItem(
                id: String(jobIndex),
                title: title,
                companyName: company,
                location: location,
                salary: salary,
                isBookmarked: isBookmarked,
                isUrgent: isUrgent,
                tags: tags
            )
            
            newJobs.append(job)
        }
        
        if isLoadMore {
            jobItems.append(contentsOf: newJobs)
        } else {
            jobItems = newJobs
        }
        
        currentPage = page
        isLoading = false
        
        // Update UI
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if isLoadMore && !newJobs.isEmpty {
                let jobSectionIndex = JobMainLayoutType.allCases.firstIndex(of: .jobList) ?? 3
                let startRow = self.jobItems.count - newJobs.count
                let endRow = self.jobItems.count
                var indexPaths: [IndexPath] = []
                for row in startRow..<endRow {
                    indexPaths.append(IndexPath(row: row, section: jobSectionIndex))
                }
                
                if indexPaths.count > 0 {
                    self.tableView.insertRows(at: indexPaths, with: .automatic)
                }
            } else {
                self.tableView.reloadData()
            }
            
            print("📊 Loaded page \(page), total jobs: \(self.jobItems.count), hasMorePages: \(self.hasMorePages)")
        }
    }
    
    @objc func searchButtonTapped() {
        print("Search button tapped - Navigate to search page")
        let alert = UIAlertController(title: "Search", message: "This will navigate to the search page.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @objc func bannerTapped() {
        print("Banner tapped - Simulate navigation to AI Job Bot")
        let alert = UIAlertController(title: "AI Assistant", message: "You tapped the AI assistant banner. This would navigate to its page.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func backToTop() {
        // Restore big mode first to ensure proper banner height/insets
        sectionHeaderBigMode = true
        setUINavigationViewWithGolderBanner()
        // After layout updates, scroll to exact top using the updated inset
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let insetTop = self.tableView.contentInset.top
            self.tableView.setContentOffset(CGPoint(x: 0, y: -insetTop), animated: true)
        }
    }
    
    func filterChanged(to type: JobFilterType) {
        currentFilterType = type
        currentPage = 1
        hasMorePages = true
        jobItems.removeAll()
        
        print("Filter changed to: \(type.title)")
        loadJobData(page: 1, isLoadMore: false)
    }
}

// MARK: - UITableViewDataSource
extension JobMainViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return JobMainLayoutType.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let sectionType = JobMainLayoutType(rawValue: section) else { return 0 }
        
        switch sectionType {
        case .categories, .segmentControl:
            return 1
        case .jobList:
            // If jobItems is empty, return 1 to show a "No Results" cell.
            return jobItems.isEmpty ? 1 : jobItems.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let sectionType = JobMainLayoutType(rawValue: indexPath.section) else {
            return tableView.dequeueReusableCell(withIdentifier: kDefaultCellID, for: indexPath)
        }
        
        switch sectionType {
        case .categories:
            let cell = tableView.dequeueReusableCell(withIdentifier: kCategoryCellID, for: indexPath) as! CategoryTableViewCell
            cell.configure(with: categoryItems)
            return cell
            
        case .segmentControl:
            let cell = tableView.dequeueReusableCell(withIdentifier: kSegmentCellID, for: indexPath) as! SegmentControlTableViewCell
            cell.configure(selectedType: currentFilterType) { [weak self] filterType in
                self?.filterChanged(to: filterType)
            }
            return cell
            
        case .jobList:
            if jobItems.isEmpty {
                let cell = tableView.dequeueReusableCell(withIdentifier: kNoResultCellID, for: indexPath)
                var content = cell.defaultContentConfiguration()
                content.text = "No jobs match the criteria"
                content.textProperties.alignment = .center
                content.textProperties.color = .secondaryLabel
                cell.contentConfiguration = content
                cell.backgroundColor = .clear
                return cell
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: kJobCellID, for: indexPath) as! JobItemTableViewCell
                let job = jobItems[indexPath.row]
                cell.configure(with: job) { [weak self] _ in 
                    self?.toggleBookmark(jobId: job.id)
                }
                return cell
            }
        }
    }
}

// MARK: - UITableViewDelegate
extension JobMainViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let sectionType = JobMainLayoutType(rawValue: indexPath.section) else { return }
        
        switch sectionType {
        case .jobList:
            let job = jobItems[indexPath.row]
            print("Selected job: \(job.title)")
            let alert = UIAlertController(title: job.title, message: "\(job.companyName)\n\(job.location)\nSalary: \(job.salary)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        default:
            break
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard let sectionType = JobMainLayoutType(rawValue: indexPath.section) else { return 44 }
        
        switch sectionType {
        case .categories:
            return 120
        case .segmentControl:
            return 60
        case .jobList:
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        guard let sectionType = JobMainLayoutType(rawValue: indexPath.section),
              sectionType == .jobList else { return }
        
        // Navigation bar animation logic (mimic original thresholds)
        if indexPath.row > goldBannerSmallModeLimit, sectionHeaderBigMode == true {
            sectionHeaderBigMode = false
            setUINavigationViewWithGolderBanner()
        } else if indexPath.row < goldBannerBigModeLimit, sectionHeaderBigMode == false {
            sectionHeaderBigMode = true
            setUINavigationViewWithGolderBanner()
        }

        // Pagination logic
        let threshold = 3
        if indexPath.row >= jobItems.count - threshold,
           hasMorePages,
           !isLoading {
            print("Loading next page: \(currentPage + 1)")
            loadJobData(page: currentPage + 1, isLoadMore: true)
        }
    }
    
    // MARK: - Scroll Detection
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Show/hide "scroll to top" button
        let showToTopButton = scrollView.contentOffset.y > 200
        if toTopButton.isHidden == showToTopButton {
             UIView.animate(withDuration: 0.3) {
                self.toTopButton.isHidden = !showToTopButton
                self.toTopButton.alpha = showToTopButton ? 1.0 : 0.0
            }
        }

        // Float effect for custom navigation view on pull-down (only in big mode, with clamp)
        if sectionHeaderBigMode {
            if scrollView.contentOffset.y < 0 {
                let delta = min(-scrollView.contentOffset.y, navigationFloatMax)
                customNavigationViewTopConstraint.constant = delta
            } else {
                customNavigationViewTopConstraint.constant = 0
            }
        } else {
            customNavigationViewTopConstraint.constant = 0
        }
    }
}

// MARK: - Helper Methods
extension JobMainViewController {
    
    private func toggleBookmark(jobId: String) {
        if let index = jobItems.firstIndex(where: { $0.id == jobId }) {
            let job = jobItems[index]
            jobItems[index] = JobItem(
                id: job.id,
                title: job.title,
                companyName: job.companyName,
                location: job.location,
                salary: job.salary,
                isBookmarked: !job.isBookmarked,
                isUrgent: job.isUrgent,
                tags: job.tags
            )
            
            if let jobSectionIndex = JobMainLayoutType.allCases.firstIndex(of: .jobList) {
                tableView.reloadRows(at: [IndexPath(row: index, section: jobSectionIndex)], with: .automatic)
            }
        }
    }
}
