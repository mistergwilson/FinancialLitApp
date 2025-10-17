import SwiftUI
import UIKit

struct VerticalPager<Content: View>: UIViewControllerRepresentable {
    @Binding var currentIndex: Int
    let pageCount: Int
    let builder: (Int) -> Content

    init(currentIndex: Binding<Int>, pageCount: Int, @ViewBuilder builder: @escaping (Int) -> Content) {
        self._currentIndex = currentIndex
        self.pageCount = pageCount
        self.builder = builder
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let vc = UIPageViewController(transitionStyle: .scroll,
                                      navigationOrientation: .vertical,
                                      options: nil)
        vc.dataSource = context.coordinator
        vc.delegate = context.coordinator

        let initial = context.coordinator.controller(at: currentIndex)
        vc.setViewControllers([initial], direction: .forward, animated: false, completion: nil)
        return vc
    }

    func updateUIViewController(_ uiViewController: UIPageViewController, context: Context) {
        let newVC = context.coordinator.controller(at: currentIndex)
        let currentVC = uiViewController.viewControllers?.first
        guard currentVC !== newVC else { return }

        let direction: UIPageViewController.NavigationDirection =
            (context.coordinator.currentIndex <= currentIndex) ? .forward : .reverse

        context.coordinator.currentIndex = currentIndex
        uiViewController.setViewControllers([newVC], direction: direction, animated: true, completion: nil)
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        let parent: VerticalPager
        var cache: [Int: UIViewController] = [:]
        var currentIndex: Int = 0

        init(parent: VerticalPager) {
            self.parent = parent
            self.currentIndex = parent.currentIndex
        }

        func controller(at index: Int) -> UIViewController {
            if let cached = cache[index] { return cached }
            let hosting = UIHostingController(rootView: parent.builder(index))
            hosting.view.backgroundColor = .clear
            cache[index] = hosting
            return hosting
        }

        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerBefore viewController: UIViewController) -> UIViewController? {
            guard currentIndex - 1 >= 0 else { return nil }
            return controller(at: currentIndex - 1)
        }

        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerAfter viewController: UIViewController) -> UIViewController? {
            guard currentIndex + 1 < parent.pageCount else { return nil }
            return controller(at: currentIndex + 1)
        }

        func pageViewController(_ pageViewController: UIPageViewController,
                                didFinishAnimating finished: Bool,
                                previousViewControllers: [UIViewController],
                                transitionCompleted completed: Bool) {
            guard completed, let visible = pageViewController.viewControllers?.first else { return }
            if let found = cache.first(where: { $0.value === visible })?.key {
                currentIndex = found
                if parent.currentIndex != found {
                    DispatchQueue.main.async {
                        self.parent.currentIndex = found
                    }
                }
            }
        }
    }
}
