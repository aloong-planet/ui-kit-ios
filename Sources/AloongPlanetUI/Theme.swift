import os
import SwiftUI

/// The colors an app is drawn in, named as in ui-kit.
public enum Theme: String, CaseIterable, Sendable {
    case purple, green

    /// The theme the app is in. The kit's colors ask for it whenever they are drawn.
    static var current: Theme {
        get { stored.withLock { $0 } }
        set { stored.withLock { $0 = newValue } }
    }

    private static let stored = OSAllocatedUnfairLock(initialState: Theme.purple)
}

extension View {
    /// Draws the app in a theme's colors. Without it the app is purple.
    ///
    ///     WindowGroup { HomePage().theme(.green) }
    ///
    /// It goes on the app's first view, and holds for the whole app, sheets included. When the theme changes, that view is
    /// made anew: what it keeps in a `@State` starts again.
    public func theme(_ theme: Theme) -> some View {
        Theme.current = theme
        return id(theme)
    }
}
