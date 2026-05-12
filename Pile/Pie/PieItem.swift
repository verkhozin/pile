import Foundation

struct PieItem: Identifiable {
    let id = UUID()
    let icon: PieIcon
    let title: String
    let children: [PieItem]?
    let action: PieAction

    init(
        icon: PieIcon,
        title: String,
        children: [PieItem]? = nil,
        action: PieAction = .none
    ) {
        self.icon = icon
        self.title = title
        self.children = children
        self.action = action
    }

    var hasChildren: Bool {
        guard let children else { return false }
        return !children.isEmpty
    }
}
