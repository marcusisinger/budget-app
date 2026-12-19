# Budget — household budget tracker

SwiftUI app for keeping a monthly household budget: categories and
subcategories with SF Symbol icons, a balance overview, and inline editors for
both levels. Changes are saved automatically whenever the category list
mutates, and reloaded on launch.

## Tech

- SwiftUI with `@StateObject` view models (`CategoryData`, `BudgetData`)
- Shipped as a Swift Package app (`Budget.swiftpm`) plus an Xcode project with
  test targets
- Category metadata (symbols, ordering) kept in plain Swift data files

Screenshots: _to come_.

## License

PolyForm Noncommercial 1.0.0 — see [LICENSE](LICENSE).
Required Notice: Copyright Marcus Isinger
