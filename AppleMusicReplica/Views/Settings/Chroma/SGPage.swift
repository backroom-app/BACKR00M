import UIKit

final class SGPage: UITableViewController {
    var _plusLocked: Bool = false


    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = UIUserInterfaceStyle(rawValue: 2)!
        tableView.separatorColor = UIColor(white: 1.0, alpha: 0.1)
        tableView.sectionHeaderTopPadding = 0.0
    }

    override func viewWillAppear(_ appear: Bool) {
        let wasPlusLocked = _plusLocked
        super.viewWillAppear(appear)
        if _plusLocked != wasPlusLocked {
            plusChanged()
        }
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
    }

    override func viewDidDisappear(_ disappear: Bool) {
        super.viewDidDisappear(disappear)
    }

    @objc func accountChanged() {
        plusChanged()
    }

    @objc func plusChanged() {
        tableView.reloadData()
    }

    @objc func spt_pageIdentifier() -> Any? {
        return "spotifyglass"
    }

    @objc func spt_pageURI() -> Any? {
        return NSURL(string: "spotify:internal:spotifyglass")
    }
}
