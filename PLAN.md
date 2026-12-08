# discourse-rfd: scaffold plan

## Purpose

Turns the informal `rfc` tag into a Request for Discussion process (see the RFD 001 proposal). An RFD is a topic in a designated category. The plugin gives it a permanent number, a lifecycle state, co-sponsors and supersede links, so anyone can tell whether a proposal is a sketch, an open ask, a settled decision or dead, and who owns it.

Users: anyone who can post in the RFD category writes RFDs. Other members co-sponsor them. Staff can step in on any of them.

## Names

| Thing | Value |
|---|---|
| repo / plugin | `discourse-rfd` |
| Ruby module | `DiscourseRfd`, `PLUGIN_NAME = "discourse-rfd"` |
| setting prefix | `discourse_rfd_` (`discourse_rfd_enabled`) |
| table prefix | `discourse_rfd_` |
| CSS block | `discourse-rfd` |
| client i18n | `js.discourse_rfd` |

## Data

`discourse_rfd_rfds`: `topic_id` (unique), `number` (unique, shown as `RFD 012`), `state` (enum: ideation, discussion, published, committed, abandoned), `superseded_by_id`, `state_changed_at`, timestamps.

`discourse_rfd_cosponsors`: `rfd_id`, `user_id`, timestamps, unique on (`rfd_id`, `user_id`).

The author is the topic's creator (`topic.user`), not stored separately.

Numbering: `max(number) + 1` inside the creating transaction under `pg_advisory_xact_lock`, with the unique index as backstop. No Postgres sequence, so numbers have no gaps.

## Server

- **Becoming an RFD:** on `:topic_created` in a category listed in `discourse_rfd_categories`, `DiscourseRfd::CreateRfd` assigns the next number with state `ideation`. Moving a topic into the category later does nothing in v1.
- **Services:**
  - `ChangeState`: author, co-sponsor or staff; any state to any state; a small-action post records each change. Setting the current state again is a no-op.
  - `AddCosponsor` / `RemoveCosponsor`: any logged-in user who can see the topic, except the author, can co-sponsor or withdraw. The author or staff can remove someone.
  - `Supersede`: author or staff. Points the old RFD at the new one and abandons it unless it was committed. A small-action post links to the replacement.
- **Routes** (engine mounted at `/rfd`): `GET /rfd` (app shell), `GET /rfd/list.json` (registry), `PUT /rfd/:topic_id/state`, `POST`/`DELETE /rfd/:topic_id/cosponsor`, `PUT /rfd/:topic_id/supersede`.
- **Serializers:** `topic_view` gets `rfd` (number, label, state, cosponsors, supersedes, superseded_by, `can_change_state`, `can_cosponsor`, `can_manage`). `topic_list_item` gets `rfd_label` and `rfd_state`, preloaded.
- **Guardian:** `can_manage_rfd?` (author or staff), `can_change_rfd_state?`, `can_cosponsor_rfd?`, `can_remove_rfd_cosponsor?`.
- **`/filter`:** `rfd-state:discussion`.

## Client

- Topic page header (`topic-above-posts`): badge, state pill, state select, co-sponsors with Co-sponsor/Withdraw, supersede links and button.
- Topic lists (`topic-list-before-status`): badge and state pill.
- Small-action icons for each state change.
- `/rfd`: registry table with a client-side state filter.

## Settings

`discourse_rfd_enabled` (bool, client), `discourse_rfd_categories` (category_list, client).

## Using core instead of building it

- The proposal's template: core's per-category topic template. The README documents it.
- The proposal's state tags: replaced by the stored state; no tag sync.
- State history: small-action posts, not a custom log.

## Decisions

- Prefer core features wherever they cover a need.
- State changes: any direction, abandon from anywhere, by the author, a co-sponsor or staff.
- "Make this an RFD" for existing or moved topics waits for a later version, modeled on core's "make wiki" post action.
- No MessageBus in v1: the small-action post already reaches other viewers live; the header refreshes on their next load.

## Out of scope for v1

Notifications on state change, title prefixing, tag sync, an admin page, migrating existing `rfc` topics.
