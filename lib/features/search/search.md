# Search (code context)

> Behaviour: `specs/005-search-recently-deleted-backup/spec.md` (`SO-01`, `SO-03.2`). Structure: `plan.md`.

## What it is
UI for one search box over Certificates, Notes and Goals, and for the page that lists every entry with a tag. It owns no data and no use case: the read model lives in `lib/shared/entry_catalog/`.

## Code
- `presentation/bloc/search_cubit.dart`, `search_state.dart`: text in, grouped hits out. States: `SearchInitialState` (hint, fewer than 2 characters), `SearchLoadingState`, `SearchLoadedState`, `SearchEmptyState`, `SearchErrorState` (standard error fields). The cubit keeps the entry index current through `WatchEntryIndex`.
- `presentation/pages/search_page.dart`: field plus `SearchResultsView`; a result is opened with `context.push(AppRoutes.entry(type, id))`, so Back returns to Search with the text kept.
- `presentation/widgets/`: `SearchHint`, `SearchNoMatches`, `SearchSkeleton`, `SearchResultsView`.
- Shared pieces it uses: `lib/shared/entry_catalog/` (`SearchEntries`, `SearchText`, `EntryRow`, `GroupedEntryList`, `HighlightedText`, `EntrySearchField`).

## Rules
- A query needs at least 2 trimmed characters; every typed word must occur in title, preview or tags (`D1`, `D2`).
- Arabic: tashkeel removed, alef forms unified; nothing else is unified.
- A failed read is an error state, never "No matches".
- Route: `/search` in the Home branch (tabs shown). Home opens it from `HomeSearchRow`.

## Open
Tag results page (`SO-03.2`) is added in slice C.
