# Agent worklog

## Milestone 1 — Discovery

- Request: use the assignment rubric to plan the work, then implement the first milestone.
- Codex added the UIKit Discovery screen, the request model, and tests for loading, cycling, retry, and overlapping requests. The screen uses one fixture service for the first load, Next, and Retry.
- A local Swift check compiled the model with the supplied fixture and verified the loading state, duplicate request guard, first failure, successful retry, and Milo → Luna → Leo → Milo sequence. All app and test files passed Swift syntax parsing.
- I reviewed and approved all the code for Milestone 1.

## Milestone 2 — Favorites and navigation

- Codex implemented the second milestone with two UIKit tabs and a shared in-memory favorites store. Returning to Discovery updates the save button and keeps the current request and cat.
- A local Swift check verified duplicate saves, insertion order, removal, saving again, and the empty list. All Swift source and test files passed syntax parsing.
- Added a unit test for the store and UI tests for navigation during loading and managing favorites across tabs.
- At my request, Codex switched Favorites to a `UITableView` with reusable cells and updated the UI test to check the row count after saving and removing cats.

## Milestone 3 — Persistence

- Codex updated the shared favorites store to save the ordered array of full cat records in `UserDefaults`. Launching with `CATINDER_RESET=1` saves an empty list before Discovery opens.
- Five separate local Swift processes checked saving, restoring full records in order, keeping a removal, resetting, and reopening after reset. All five checks passed.
- Added store tests with isolated preferences and a UI test that terminates and relaunches the app between checks.
- I reviewed and approved the changes for Milestone 3.
