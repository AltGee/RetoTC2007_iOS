//
//  SwipeBack.swift
//  fer
//
//  Every screen of the app hides the system navigation bar (.toolbar(.hidden, for: .navigationBar))
//  to draw its own header. When the bar is hidden, iOS also turns off the "swipe from the left
//  edge to go back" gesture. This turns it back on for every NavigationStack of the app.
//

import UIKit

// NavigationStack uses a UINavigationController underneath, so the change is made there.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {

    override open func viewDidLoad() {
        super.viewDidLoad()
        // With us as its delegate, the back gesture asks gestureRecognizerShouldBegin
        // instead of being blocked because the bar is hidden.
        interactivePopGestureRecognizer?.delegate = self
    }

    // Only when there is a screen to go back to (never on the first screen of a tab).
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
