# What each highlight colour means

**Not decided yet.** Stub made 2026-11-28 from the old requirements doc.
Settle this before user highlights are built (roadmap row: Study space).

## The proposed rule

Each highlight colour stands for one thing:

| Colour | Means |
|---|---|
| Mint green | "You did this": the user's own highlights |
| Lavender | "We found this": search matches |
| Soft amber | "You are here": the current focus |

## What the code does today

In the light theme (`lib/core/theme/app_colors.dart`, used in
`text_entry_widget.dart`), lavender marks search matches, as the rule says.
Mint green marks the current in-page match and the tapped dictionary word,
and soft amber is the text selection. So the rule would move the current match
from mint to amber.

The settled [dark theme spec](warm-dark-theme.md#highlights) keeps mint for the
current match and the tapped word, and gold for the selection. Adopting the
rule means changing that spec too.
