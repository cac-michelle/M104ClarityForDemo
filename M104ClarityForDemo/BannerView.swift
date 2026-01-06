//
//  BannerView.swift
//  MVP Demo
//
//  A reusable banner view extracted from BannerTableViewCell for use outside table cells.
//

import UIKit

class BannerView: UIView {
    private let scrollView = UIScrollView()
    private let pageControl = UIPageControl()

    // Auto Scroll
    private var autoScrollTimer: Timer?
    private var bannerItems: [BannerItem] = []
    private let autoScrollInterval: TimeInterval = 3.0
    var onPageChanged: ((Int) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .clear

        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self

        pageControl.currentPageIndicatorTintColor = .systemBlue
        pageControl.pageIndicatorTintColor = .systemGray4
        pageControl.isHidden = true // hide internal indicator; controller owns visible one

        addSubview(scrollView)
        addSubview(pageControl)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        pageControl.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),

            pageControl.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 8),
            pageControl.centerXAnchor.constraint(equalTo: centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }

    func configure(with banners: [BannerItem]) {
        // Clear previous
        scrollView.subviews.forEach { $0.removeFromSuperview() }

        self.bannerItems = banners
        pageControl.numberOfPages = banners.count
        pageControl.currentPage = 0

        // Layout banner pages horizontally
        for (index, banner) in banners.enumerated() {
            let bannerView = createBannerView(banner: banner)
            scrollView.addSubview(bannerView)
            bannerView.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                bannerView.topAnchor.constraint(equalTo: scrollView.topAnchor),
                bannerView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
                bannerView.widthAnchor.constraint(equalTo: widthAnchor),
                bannerView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),
                bannerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CGFloat(index) * UIScreen.main.bounds.width)
            ])
        }

        // Set content size based on screens; use bounds width at runtime
        scrollView.contentSize = CGSize(width: CGFloat(banners.count) * UIScreen.main.bounds.width, height: 1)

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

    // MARK: - Auto Scroll
    private func startAutoScroll() {
        stopAutoScroll()
        guard bannerItems.count > 1 else { return }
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

extension BannerView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x / UIScreen.main.bounds.width)
        let page = Int(pageIndex)
        pageControl.currentPage = page
        onPageChanged?(page)
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        stopAutoScroll()
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { startAutoScroll() }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        startAutoScroll()
    }
}
