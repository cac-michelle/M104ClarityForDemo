//
//  TableViewCells.swift
//  MVP Demo
//
//  Custom table view cells for JobMainViewController
//

import UIKit

// MARK: - Job Item Cell
class JobItemTableViewCell: UITableViewCell {
    
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let companyLabel = UILabel()
    private let locationLabel = UILabel()
    private let salaryLabel = UILabel()
    private let bookmarkButton = UIButton(type: .system)
    private let urgentLabel = UILabel()
    private let tagsStackView = UIStackView()
    
    private var bookmarkCallback: ((String) -> Void)?
    private var jobId: String = ""
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // Container setup
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 4
        containerView.layer.shadowOpacity = 0.1
        
        contentView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Title label
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 2
        
        // Company label
        companyLabel.font = .systemFont(ofSize: 14, weight: .medium)
        companyLabel.textColor = .secondaryLabel
        
        // Location label
        locationLabel.font = .systemFont(ofSize: 14)
        locationLabel.textColor = .tertiaryLabel
        
        // Salary label
        salaryLabel.font = .systemFont(ofSize: 14, weight: .medium)
        salaryLabel.textColor = .systemBlue
        
        // Bookmark button
        bookmarkButton.setImage(UIImage(systemName: "bookmark"), for: .normal)
        bookmarkButton.setImage(UIImage(systemName: "bookmark.fill"), for: .selected)
        bookmarkButton.addTarget(self, action: #selector(bookmarkTapped), for: .touchUpInside)
        
        // Urgent label
        urgentLabel.text = "Urgent"
        urgentLabel.font = .systemFont(ofSize: 12, weight: .bold)
        urgentLabel.textColor = .white
        urgentLabel.backgroundColor = .systemRed
        urgentLabel.layer.cornerRadius = 4
        urgentLabel.clipsToBounds = true
        urgentLabel.textAlignment = .center
        urgentLabel.isHidden = true
        
        // Tags stack view
        tagsStackView.axis = .horizontal
        tagsStackView.spacing = 8
        tagsStackView.distribution = .fillProportionally
        
        // Add subviews
        [titleLabel, companyLabel, locationLabel, salaryLabel, bookmarkButton, urgentLabel, tagsStackView].forEach {
            containerView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Container
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            // Bookmark button
            bookmarkButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            bookmarkButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            bookmarkButton.widthAnchor.constraint(equalToConstant: 24),
            bookmarkButton.heightAnchor.constraint(equalToConstant: 24),
            
            // Urgent label
            urgentLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            urgentLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            urgentLabel.widthAnchor.constraint(equalToConstant: 40),
            urgentLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: urgentLabel.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: bookmarkButton.leadingAnchor, constant: -8),
            
            // Company
            companyLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            companyLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            companyLabel.trailingAnchor.constraint(equalTo: bookmarkButton.leadingAnchor, constant: -8),
            
            // Location
            locationLabel.topAnchor.constraint(equalTo: companyLabel.bottomAnchor, constant: 4),
            locationLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            
            // Salary
            salaryLabel.topAnchor.constraint(equalTo: companyLabel.bottomAnchor, constant: 4),
            salaryLabel.trailingAnchor.constraint(equalTo: bookmarkButton.leadingAnchor, constant: -8),
            
            // Tags
            tagsStackView.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 8),
            tagsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            tagsStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            tagsStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with job: JobItem, bookmarkCallback: @escaping (String) -> Void) {
        self.jobId = job.id
        self.bookmarkCallback = bookmarkCallback
        
        titleLabel.text = job.title
        companyLabel.text = job.companyName
        locationLabel.text = job.location
        salaryLabel.text = job.salary
        bookmarkButton.isSelected = job.isBookmarked
        urgentLabel.isHidden = !job.isUrgent
        
        // Setup tags
        tagsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        job.tags.forEach { tagText in
            let tagLabel = createTagLabel(text: tagText)
            tagsStackView.addArrangedSubview(tagLabel)
        }
    }
    
    private func createTagLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12)
        label.textColor = .systemBlue
        label.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.heightAnchor.constraint(equalToConstant: 24).isActive = true
        label.widthAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
        return label
    }
    
    @objc private func bookmarkTapped() {
        bookmarkCallback?(jobId)
    }
}

// MARK: - Banner Cell
class BannerTableViewCell: UITableViewCell {
    
    private let scrollView = UIScrollView()
    private let pageControl = UIPageControl()
    
    // MARK: - Auto Scroll Properties
    private var autoScrollTimer: Timer?
    private var bannerItems: [BannerItem] = []
    private let autoScrollInterval: TimeInterval = 3.0 // 3 seconds
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        
        pageControl.currentPageIndicatorTintColor = .systemBlue
        pageControl.pageIndicatorTintColor = .systemGray4
        
        contentView.addSubview(scrollView)
        contentView.addSubview(pageControl)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: contentView.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 160),
            
            pageControl.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 8),
            pageControl.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    
    func configure(with banners: [BannerItem]) {
        scrollView.subviews.forEach { $0.removeFromSuperview() }
        
        self.bannerItems = banners
        pageControl.numberOfPages = banners.count
        pageControl.currentPage = 0
        
        for (index, banner) in banners.enumerated() {
            let bannerView = createBannerView(banner: banner)
            scrollView.addSubview(bannerView)
            
            bannerView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                bannerView.topAnchor.constraint(equalTo: scrollView.topAnchor),
                bannerView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
                bannerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CGFloat(index) * UIScreen.main.bounds.width),
                bannerView.widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width),
                bannerView.heightAnchor.constraint(equalToConstant: 160)
            ])
        }
        
        scrollView.contentSize = CGSize(width: CGFloat(banners.count) * UIScreen.main.bounds.width, height: 160)
        
        // Start auto scroll if there are multiple banners
        startAutoScroll()
    }
    
    private func createBannerView(banner: BannerItem) -> UIView {
        let view = UIView()
        view.backgroundColor = .systemBlue.withAlphaComponent(0.8)
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        
        let titleLabel = UILabel()
        titleLabel.text = banner.title
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = banner.subtitle
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .white
        subtitleLabel.textAlignment = .center
        
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -10),
            
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4)
        ])
        
        return view
    }
    
    // MARK: - Auto Scroll Methods
    private func startAutoScroll() {
        stopAutoScroll() // Stop any existing timer
        
        guard bannerItems.count > 1 else { return } // No need to auto scroll if only one banner
        
        autoScrollTimer = Timer.scheduledTimer(withTimeInterval: autoScrollInterval, repeats: true) { [weak self] _ in
            self?.scrollToNextPage()
        }
    }
    
    private func stopAutoScroll() {
        autoScrollTimer?.invalidate()
        autoScrollTimer = nil
    }
    
    private func scrollToNextPage() {
        guard bannerItems.count > 1 else { return }
        
        let currentPage = pageControl.currentPage
        let nextPage = (currentPage + 1) % bannerItems.count
        
        let nextOffset = CGFloat(nextPage) * UIScreen.main.bounds.width
        scrollView.setContentOffset(CGPoint(x: nextOffset, y: 0), animated: true)
        pageControl.currentPage = nextPage
    }
    
    deinit {
        stopAutoScroll()
    }
}

// MARK: - UIScrollViewDelegate
extension BannerTableViewCell: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x / UIScreen.main.bounds.width)
        pageControl.currentPage = Int(pageIndex)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        // User started manual scrolling, pause auto scroll
        stopAutoScroll()
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            // If not decelerating, restart auto scroll immediately
            startAutoScroll()
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        // Scrolling finished, restart auto scroll
        startAutoScroll()
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        // Auto scroll animation finished, this is called when we programmatically scroll
        // We don't restart timer here since it's already running
    }
}

// MARK: - Category Cell
class CategoryTableViewCell: UITableViewCell {
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        return cv
    }()
    
    private var categories: [CategoryItem] = []
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CategoryCollectionViewCell.self, forCellWithReuseIdentifier: "CategoryCell")
        
        contentView.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with categories: [CategoryItem]) {
        self.categories = categories
        collectionView.reloadData()
    }
}

// MARK: - Category Collection View Cell
class CategoryCollectionViewCell: UICollectionViewCell {
    
    private let iconLabel = UILabel()
    private let titleLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.1
        
        iconLabel.font = .systemFont(ofSize: 24)
        iconLabel.textAlignment = .center
        
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 2
        
        addSubview(iconLabel)
        addSubview(titleLabel)
        
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            iconLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 4),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }
    
    func configure(with category: CategoryItem) {
        iconLabel.text = category.icon ?? "💼"
        titleLabel.text = category.name
    }
}

// MARK: - Category CollectionView Delegate
extension CategoryTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCollectionViewCell
        cell.configure(with: categories[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 80, height: 80)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let category = categories[indexPath.item]
        print("Selected category: \(category.name)")
    }
}

// MARK: - Segment Control Cell
class SegmentControlTableViewCell: UITableViewCell {
    
    private let segmentedControl = UISegmentedControl()
    private var selectionCallback: ((JobFilterType) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        JobFilterType.allCases.enumerated().forEach { index, filterType in
            segmentedControl.insertSegment(withTitle: filterType.title, at: index, animated: false)
        }
        
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        
        contentView.addSubview(segmentedControl)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            segmentedControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            segmentedControl.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(selectedType: JobFilterType, callback: @escaping (JobFilterType) -> Void) {
        segmentedControl.selectedSegmentIndex = selectedType.rawValue
        self.selectionCallback = callback
    }
    
    @objc private func segmentChanged() {
        guard let filterType = JobFilterType(rawValue: segmentedControl.selectedSegmentIndex) else { return }
        selectionCallback?(filterType)
    }
}
