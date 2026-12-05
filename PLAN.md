# Catinder implementation plan

Follow [TASKS_AND_GRADES.md](TASKS_AND_GRADES.md) for the 12 base points and 4 optional bonus points.

## Milestone 1 — Discovery (tasks 1–2)

1. Replace the UIKit placeholder with a Discovery screen. On each launch, create one offline `FixtureCatService`. Set `failFirst` to true only for the `fail-first` scenario.
2. Open Discovery on launch and request the first cat. Use the same async method for Next and Retry. Allow one request at a time and keep the UI responsive.
3. Use the supplied `Cat`, `CatService`, and `FixtureCatService` interfaces, fixture data, and delays as provided. Load cats from this service even when no scenario is set.

**Acceptance criteria**

- While loading, show `cat.loading`, hide the image and name, and disable Next, Favorite, and Retry.
- On success, `cat.image` shows the SF Symbol from `imageName`, and `cat.name` exposes the cat ID as its accessibility value. Starting with Milo, `cat.next` cycles through Luna, Leo, then Milo again.
- On failure, show `cat.error` and `cat.retry`. In the `fail-first` scenario, one retry displays Milo.

## Milestone 2 — Favorites and navigation (tasks 3 and 5)

1. Share an ordered list of cats between the two screens. Use the cat ID to prevent duplicates.
2. Keep Discovery and its current request alive when switching screens. Assign the exact accessibility identifiers from the assignment.

**Acceptance criteria**

- Saving Milo twice with `cat.favorite`, then saving Luna, displays Milo above Luna. Removing Milo with `favorite.remove.milo` and saving him again places him last.
- Each `favorite.<id>` exposes its cat ID as its accessibility value and has a `favorite.remove.<id>` button. An empty list shows `favorites.empty`, including after the last removal.
- `nav.favorites` and `nav.discovery` work during loading. Switching screens preserves favorites. Returning to Discovery preserves the current cat without starting another request.

## Milestone 3 — Persistence (task 4)

1. Save the ordered array of full `Cat` records in `UserDefaults` after each addition or removal.
2. Restore favorites before showing Discovery. Clear them on launch when `CATINDER_RESET=1`.

**Acceptance criteria**

- After relaunch, saved cats retain their order, IDs, breed data, and image names. A removed cat stays removed on the next launch.
- Launching with reset shows an empty Favorites screen.

## Milestone 4 — Breed filters (optional bonus)

1. On Discovery, connect `breed.all`, `breed.tabby`, and `breed.siamese` to the service arguments `nil`, `"tabby"`, and `"siamese"`, respectively. Selection requests a cat immediately. Next and Retry use the active filter on the same service.
2. Save the selected filter between launches. Set the accessibility value of `breed.selection` to `all`, `tabby`, or `siamese`.

**Acceptance criteria**

- Tabby cycles through Milo, Leo, and Milo. Siamese always shows Luna. Switching back to a filter resumes its sequence.
- Relaunch restores the selected breed and starts its sequence from the first cat. Reset restores `all`.
- A cat saved under one filter remains available to remove after switching filters.

## Verification plan

1. Add unit tests for duplicate saves, removal and re-addition, and restoring full cat records in order.
2. Add offline UI tests for `CATINDER_SCENARIO` values `success`, `loading`, and `fail-first`. Use XCUITest to check exact identifiers, accessibility values, and whether each available action is hittable. Inspect the cat image on the simulator.
3. Test persistence across real app launches. Reset once, save two cats, relaunch without reset, remove one, then relaunch again. If implementing the bonus, also check the saved filter and its reset behavior.
4. Keep `Catinder.xcodeproj`, the `Catinder` scheme, and the filesystem-synchronized `CatinderUITests` target and source directory. Reserve `HW4GradingTests.swift` and the `HW4GradingTests` class for staff tests. Run the test command in [README.md](README.md) with Xcode 26.3 and an iPhone 17 simulator on iOS 26.
5. Record decisions, AI use under the course policy, and actual test results in [AGENT_WORKLOG.md](AGENT_WORKLOG.md). Verify that both root files, `PLAN.md` and `AGENT_WORKLOG.md`, use UTF-8 and each contains at least 100 non-whitespace characters. Follow [SUBMISSION.md](SUBMISSION.md) for delivery.
