# discourse-rfd

Numbered Request for Discussion (RFD) topics for Discourse.

Every new topic in a designated category becomes an RFD. It gets a permanent number (`RFD 012`) and a lifecycle state, can be co-sponsored by other members, and can be marked superseded by a later RFD. Readers can see at a glance whether a proposal is a sketch, an open ask for feedback, a settled decision or dead, and who owns it.

## States

| State | Meaning |
|---|---|
| Ideation | A sketch. No obligation for anyone to engage. |
| Discussion | Active. The author is asking for feedback. |
| Published | Discussion has concluded and the outcome is recorded in the topic. |
| Committed | Fully implemented. Kept for future archaeology. |
| Abandoned | Not pursued. The reason is recorded in the topic. |

The author, any co-sponsor or staff can move an RFD to any state. Each change is recorded in the topic timeline.

## Features

- Sequential numbering with no gaps, assigned when the topic is created
- State badge on topic lists and the topic page
- Co-sponsors: any member who can see the RFD can co-sponsor or withdraw; the author and staff can remove co-sponsors
- Supersede links: the author or staff can mark an RFD as superseded by another RFD number, which abandons it unless it was committed
- `/rfd`: a registry of every RFD you can see, filterable by state
- `/filter?q=rfd-state:discussion` (comma-separate several states)

## Setup

1. Enable `discourse_rfd_enabled`.
2. Add one or more categories to `discourse_rfd_categories`.
3. Give each RFD category a topic template (category settings > Topic template), for example:

```markdown
**Supersedes:** RFD NNN (if applicable)

## Summary
One paragraph. What are you proposing and why?

## Context
What's the current situation?

## Proposal
The idea.

## Trade-offs
What does this cost? What breaks?

## Open questions
Specific things you want feedback on.

## Decision
What was decided, who decided it, and the key reasons.
```

The author, co-sponsors and state are tracked by the plugin, so the template doesn't need them.

Topics created before the category was added, or moved into it later, do not become RFDs.

## Development

Tests and lint run in a [dv](https://github.com/discourse/dv) agent with this checkout bind-mounted:

```bash
dv new rfd --plugin-local "$PWD"
make test     # rspec
make qunit    # QUnit
make lint     # or: make fix
```

## License

MIT
