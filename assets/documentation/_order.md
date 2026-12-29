<!--
The navigational spine, not a generated table of contents. D-033 defines
four global sections and nine purpose groups; this page orders and
characterises both for a reader who does not yet know which group their
problem lives in. The group order and the one-line descriptions are
editorial judgement, not derived from filenames — every description below
is drawn from the page it describes, most of them close to that page's own
Definition sentence, not invented independently of it.

Migrated from docs/component-docs/pilot/index.md to
assets/documentation/_order.md per D-041(a), which names this exact file
("the reader-journey ordering") as the fourth thing under
assets/documentation/, alongside start-here.md and the two content
directories. Per D-042(e), _order.md is not a page and is exempt from the
heading vocabulary entirely — including the lead-prose rule that binds
even start-here.md. All 58 links below were mechanically rewritten to the
new two-level path shape (foundations/<slug>.md, components/<slug>.md,
patterns/<slug>.md) rather than hand-edited, and cross-checked against the
full file list — 45 components + 9 foundations + 3 patterns + start-here.
-->

# Reading order

Start with [Start here](start-here.md) if you haven't installed the colour set or wired up
direction yet — this page assumes that's done and helps you find the component or rule you
actually need.

## How this is ordered

Not alphabetically. The nine component groups below are ordered the way building a screen
actually goes: orient the user, give them somewhere to put things, tell them what those things
are, let them tell you something back, act on it, show them more when the flow needs it, and tell
them what happened along the way. If you arrived here already knowing "I need a `Select`," search
is faster than reading this top to bottom — this ordering is for the more common case, where you
know the problem but not yet which of nine groups answers it.

## Foundations

The rules every component page assumes and never repeats. Read the one that's actually blocking
you; nobody reads all nine in order.

- [Colour](foundations/colour.md) — colour is consumed by role name, never by hex; role names
  resolve per theme and brightness.
- [Type](foundations/type.md) — one twelve-step ramp, two roles, two scripts — and a live freeze on
  adding to it.
- [Spacing and geometry](foundations/spacing-geometry.md) — two base-3 ramps, plus the small fixed
  exceptions (touch target, border widths, icon sizes, the one legal shadow).
- [Motion](foundations/motion.md) — one duration scale, one easing curve, one press transform.
- [Icons](foundations/icons.md) — one font, exactly two weights, a fallback contract for what isn't
  in the vocabulary.
- [Sports](foundations/sports.md) — sport identity is carried by icon and background together;
  neither may be the only carrier.
- [Vibes](foundations/vibes.md) — the 119 post moods as a label and a palette tone; no emoji.
- [Interaction](foundations/interaction.md) — the one shared focus ring, press scale and overlay
  scrim every interactive thing composes.
- [Themes and brightness](foundations/themes.md) — fourteen resolved palettes; thirteen roles never
  move, three re-tint.
- [Bidirectionality](foundations/bidirectionality.md) — where this system's mirroring deliberately
  stops, and the handful of places direction changes what a position means.

## Components

### 1 · Navigation — orienting the user: where they are, and how they move

The first thing on most screens, and the reason it comes first here.

- [TopBar](components/top-bar.md) — the app's identity row: wordmark, trailing actions, account
  avatar.
- [BottomBar](components/bottom-bar.md) — the primary destination switcher, plus the create action.
- [SideNavigation](components/side-navigation.md) — the same destinations at the side of a window wider
  than a phone.
- [PageLayout](components/page-layout.md) — the eight page types, laid out for the window's size.
- [TabBar](components/tab-bar.md) — the four-slot icon bar for top-level sections.
- [Tabs](components/tabs.md) — switching between peer views of one screen.
- [TabPager](components/tab-pager.md) — tabs over swipeable pages that keep their scroll
  position.
- [StepProgress](components/step-progress.md) — the segmented bar that says which step of a flow you are on.
- [PageDots](components/page-dots.md) — the position dots under a carousel.
- [PageHeader](components/page-header.md) — a listing screen's title, location row and icon actions.
- [ConversationHeader](components/conversation-header.md) — the top bar of a conversation: back, a
  tappable identity, overflow.

### 2 · Content containers — holding what you show

Two tiers, and the tier is the point, not a filing accident. **Shells** are the generic chrome
every specific card composes — one component, several paint variants, no content opinions of its
own. **Composed cards** are finished, specific things built on those shells that you hand real data
to: a `CardTicket` isn't a variant of `Card`, it's a separate widget with its own API that happens
to be built from `Card`'s shell underneath. That's why it has its own page below `Card` rather than
sitting beside it as another entry in `Card`'s own variant list.

**Shells**
- [Text](components/text.md) — a run of words in one ramp step, weight and colour chosen by role.
- [Card](components/card.md) — the shared shell, five paint variants, used by every specific card
  below.
- [Surface](components/surface.md) — the flat container primitive everything with a fill and a
  hairline composes, including `Card` itself.
- [Section](components/section.md) — a titled group of content, with an optional trailing action.
- [KeyValueRow](components/key-value-row.md) — a read-only label and its value, with long values wrapping.
- [TransactionRow](components/transaction-row.md) — one money line in a history list: tile, title, status, amount.
- [Accordion](components/accordion.md) — collapsible sections for content that's secondary but not
  hidden.
- [IconTile](components/icon-tile.md) — the tinted square that holds one glyph.
- [IconStack](components/icon-stack.md) — a short row of overlapping circles, one small picture in each.

**Composed cards**
- [CardEvent](components/card-event.md) — the event card, in three densities.
- [CardEventResult](components/card-event-result.md) — a game or meet-up in a search result: date tile, kind, title, place and a pill action.
- [CardVenue](components/card-venue.md) — a venue in a listing: cover, name, place, tags and price.
- [MetaLine](components/meta-line.md) — a glyph and short facts split by dots: where, how far, how long.
- [CardGame](components/card-game.md) — a game in a listing: title, tags, day and time, progress, price and join.
- [CardUpcoming](components/card-upcoming.md) — a game you are in, on a tinted tile with a countdown ring.
- [CardUpcomingRail](components/card-upcoming-rail.md) — the narrow upcoming tile for a rail: date block, title, venue and a small ring.
- [MeetupAttendees](components/meetup-attendees.md) — who is going to a meetup: avatar stack, going count and capacity.
- [HostCard](components/host-card.md) — who runs a meetup: avatar, role, name and a pill action.
- [CardHouse](components/card-house.md) — a house (a recurring room series) as one row.
- [CardPricing](components/card-pricing.md) — one subscription plan as a selectable tile.
- [CardTicket](components/card-ticket.md) — a booking as a ticket, with its own type scale.
- [SportTracker](components/sport-tracker.md) — the sport profile's cards: title, tier, minutes, efficiency, points, completed matches and recent match.
- [StatTile](components/stat-tile.md) — the bento stat tile used across the profile screens.
- [ProfileRow](components/profile-row.md) — the profile list row: lead block, title, sub-line and tag on a card or status tint.
- [LinkChip](components/link-chip.md) — the small copy-link pill beside a handle.
- [PanelCard](components/panel-card.md) — the framed panel with a header, an inset body and a footer.
- [ChecklistPanel](components/checklist-panel.md) — the task rows inside a panel.
- [IconList](components/icon-list.md) — a short list of lines each led by one glyph, with an optional title.
- [MemberListPanel](components/member-list-panel.md) — people rows with an add or remove button.
- [Message](components/message.md) — one message bubble for every ownership, context, content and delivery case.
- [MessageThread](components/message-thread.md) — the conversation timeline: grouping, rhythm and scroll anchoring.
- [Messaging foundations](components/messaging-foundations.md) — the chat rhythm and the four semantic maps every messaging component reads.
- [MutualsCard](components/mutuals-card.md) — avatars beside a line of context.
- [PhotoHero](components/photo-hero.md) — a photograph carrying a badge and a display title.
- [TipRail](components/tip-rail.md) — swipeable tip cards with their page dots.
- [CardPoll](components/card-poll.md) — a poll result with bars and a vote count.
- [CardRoom](components/card-room.md) — a room with its participant avatars.
- [CardActiveRoom](components/card-active-room.md) — a live room with its speaker and join action.
- [ConversationContext](components/conversation-context.md) — the activity header pinned above a game conversation.
- [MiniPlayer](components/mini-player.md) — the collapsed room player.
- [SpeakerGrid](components/speaker-grid.md) — the room's speakers in three columns.
- [MessageReplyReference](components/message-reply-reference.md) — the quoted message above a reply.
- [SharedObjectCard](components/shared-object-card.md) — a game, venue or player shared in a thread.
- [PostRow](components/post-row.md) — one post in the Home Feed: author, place, body and the like, reply and share actions.
- [NewsCard](components/news-card.md) — one story in the News tab: media, figures, title and excerpt.
- [UpcomingReminder](components/upcoming-reminder.md) — the next games on the Home Feed: a card with a countdown ring, a stack, a list or a strip.
- [Image](components/image.md) — a network photo in a token-radius frame, with placeholder, error state and optional scrim.
- [ActivityRow](components/activity-row.md) — one entry in the Active tab: who, what, where, when and an action.
- [CommentRow](components/comment-row.md) — one reply under a post: author, time, body, an optional attachment and the like and reply actions.

### 3 · Identity and status — who or what a piece of content is

- [Avatar](components/avatar.md) — a person's circular, deterministically generated portrait.
- [ProviderMark](components/provider-mark.md) — the vendors' own Google and Apple sign-in marks, unmodified.
- [Badge](components/badge.md) — the pill that labels a row, a card or a tab.
- [ListingTag](components/listing-tag.md) — the small pill a listing card labels itself with.
- [Rating](components/rating.md) — a score, shown or collected.
- [HeroIcon](components/hero-icon.md) — the large round glyph that heads a success or empty screen.
- [ConversationRow](components/conversation-row.md) — one conversation in the inbox: identity, latest activity, unread and status.
- [ConversationAvatar](components/conversation-avatar.md) — a conversation's avatar with its kind badge and presence dot.

### 4 · Selection and input — capturing what the user tells you

The largest group, because a form has the most distinct pieces. `FieldShell` and
`PickerFieldShell` are listed here too, even though neither is something you place directly —
they're the chrome every other field in this list is built from, and understanding one explains a
lot about the rest.

- [TextField](components/text-field.md) — the flat input, in five shapes.
- [SearchField](components/search-field.md) — the search input, with a clear button while it holds a query.
- [HighlightedText](components/highlighted-text.md) — a search result's text with the matched part picked out.
- [SelectableCard](components/selectable-card.md) — a tappable card that is either chosen or not.
- [SortControl](components/sort-control.md) — how a view-all list lets the reader change its order.
- [FilterRail](components/filter-rail.md) — the applied filters as removable chips, and a labelled option group for a filter sheet.
- [ChipRail](components/chip-rail.md) — a scrolling row of selectable chips, one or two rows, with the chosen chip kept in view.
- [Select](components/select.md) — choosing one or more values from a known list.
- [Checkbox](components/checkbox.md) — a flat, independent on/off control.
- [Radio](components/radio.md) — one choice in a mutually exclusive set.
- [Toggle](components/toggle.md) — a switch whose change takes effect immediately.
- [Slider](components/slider.md) — a value, or a bounded range, on a continuous axis.
- [Stepper](components/stepper.md) — a small bounded integer, nudged rather than typed.
- [CodeInput](components/code-input.md) — one-time-code and PIN entry.
- [InputRow](components/input-row.md) — the settings-list row: leading slot, text, trailing slot.
- [ChatComposer](components/chat-composer.md) — the message input, with attach, emoji, quick replies and send.
- [ReplyComposer](components/reply-composer.md) — the reply bar under a post, with a reply target, attachments and send.
- [AttachmentChip](components/attachment-chip.md) — one removable attachment: a thumbnail, or an icon and a label.
- [ReactionPicker](components/reaction-picker.md) — the six reactions in one pill, to choose from.
- [FieldShell](components/field-shell.md) — the internal chrome every text-entry field paints from.
- [PickerFieldShell](components/picker-field-shell.md) — the internal chrome every
  typed-or-picked field paints from.
- [PickerField](components/picker-field.md) — the shell plus a ready-made responsive picker
  surface.

### 5 · Date and time — the one input concern too large to fold into the last group

- [DateField](components/date-field.md) — a date, or a date range, typed or picked.
- [DateColumns](components/date-columns.md) — a date picked from day, month and year lists.
- [TimeField](components/time-field.md) — a time of day, typed or picked.
- [Calendar](components/calendar.md) — the month grid, standalone, used as-is by every date picker.
- [TimePicker](components/time-picker.md) — the hour/minute/meridiem picker that pairs with it.

### 6 · Actions — letting the user act

- [Button](components/button.md) — the one control for a tappable action, ten tones, three sizes.
- [TextLink](components/text-link.md) — a brand-coloured link, on its own line or inside a sentence.
- [Inert](components/inert.md) — dims a block and stops it taking input while it is unavailable.
- [OnColorIconButton](components/on-color-icon-button.md) — a round, translucent icon button on a coloured hero.
- [RsvpCta](components/rsvp-cta.md) — the call to action for a meetup in every RSVP state.
- [FavouriteButton](components/favourite-button.md) — the square heart well that saves a venue or listing.
- [Fab](components/fab.md) — the one floating action button, and the one deliberate exception to
  this system's flatness.
- [Chip](components/chip.md) — filtering and tagging, tappable or static.
- [SwipeAction](components/swipe-action.md) — row actions revealed by swiping toward the start.

### 7 · Presentation — surfacing more than the flow can hold

- [Dialog](components/dialog.md) — the modal that interrupts to get one decision.
- [Sheet](components/sheet.md) — the canonical bottom sheet.
- [ActionRow](components/action-row.md) — one action in a sheet: a glyph, a name and a note on a sunken tile.
- [SheetList](components/sheet-list.md) — a bounded, scrolling list for the body of a sheet.
- [Menu](components/menu.md) — the anchored popover for a list of actions or options.
- [Tooltip](components/tooltip.md) — a short label for a control that carries no visible text.
- [Messaging thread parts](components/messaging-thread-parts.md) — the skeleton, connection notice, older-messages
  pager, composer state notice and time mark around a message thread.

### 8 · Status and feedback — telling the user what happened

- [Banner](components/banner.md) — a persistent, in-flow message about the screen it's on.
- [ProgressCard](components/progress-card.md) — one stage of a multi-stage goal: badge, tick, count and a bar.
- [ConversationNotice](components/conversation-notice.md) — a banner inside a message thread.
- [InlineMessage](components/inline-message.md) — one line of status text with a glyph, under the control it explains.
- [ReactionGroup](components/reaction-group.md) — the reaction tallies under a message.
- [Toast](components/toast.md) — a transient, queued notification that survives navigation.
- [ActionArea](components/action-area.md) — the bottom navigation as one surface for loading,
  progress and status, morphing out of the action button.
- [NavigationFeedback](components/navigation-feedback.md) — a Toast or Banner presented from the
  bottom navigation, grown out of the action footprint.
- [NavigationActivity](components/navigation-activity.md) — loading and progress on the bottom
  navigation's action footprint: a spinner, a ring, or a grown progress row.
- [NavigationStatus](components/navigation-status.md) — one persistent surface on the bottom
  navigation that carries an operation from loading or progress to its result.
- [Spinner](components/spinner.md) — the system's only indeterminate loading indicator.
- [Refresh](components/refresh.md) — pull-to-refresh, drawn with the system Spinner.
- [ProgressBar](components/progress-bar.md) — progress with a known end, or a busy bar when there
  isn't one.
- [ProgressStages](components/progress-stages.md) — the named stages of a setup, each pending, running, done or failed.
- [Skeleton](components/skeleton.md) — placeholder geometry for content that hasn't arrived yet.
- [ListingSkeleton](components/listing-skeleton.md) — one listing card's loading placeholder, in that card's shape.
- [EmptyState](components/empty-state.md) — the "nothing here yet" state, and the only one this
  system has.
- [SystemMessage](components/system-message.md) — product-generated activity in a conversation, never a bubble.
- [TypingIndicator](components/typing-indicator.md) — three dots, with or without a name line, while someone types.
- [Ring](components/ring.md) — a gauge drawn as a ring: a tick countdown, a completion arc or a
  progress ring, with a centre slot.

### 9 · Structure — the one thing that separates, and nothing else

- [Page](components/page.md) — the screen scaffold: page background, safe area, top bar, body and bottom bar.
- [FlowPage](components/flow-page.md) — the onboarding screen template: back, progress, title, body and one primary action.
- [CreationFlowPage](components/creation-flow.md) — the dark class and course creation steps and their parts.
- [TileGrid](components/tile-grid.md) — equal tiles in fixed columns, each row as tall as its tallest tile.
- [Fade](components/fade.md) — the page-colour wash that lets a list run out beneath a bottom bar.
- [DetailHeader](components/detail-header.md) — the coloured band that opens a detail screen.
- [GalleryHero](components/gallery-hero.md) — the paged photo hero with captions and dots.
- [ActionBar](components/action-bar.md) — the price and call to action pinned to a detail screen's bottom.
- [ListRow](components/list-row.md) — a row (and its rounded group) for squads, contacts and facts.
- [Headcount](components/headcount.md) — avatars, a headline figure and a fill bar.
- [Divider](components/divider.md) — the only line this system draws between things.
- [Gap](components/gap.md) — one spacing step of empty space, the only spacer.
- [DateSeparator](components/date-separator.md) — the day boundary pill in a conversation timeline.
- [UnreadDivider](components/unread-divider.md) — the brand-coloured "new messages" boundary.

## Patterns

Not components — the rule for choosing **between** components that already answer overlapping
questions. Read a pattern page when you know several components could work and don't yet know
which; read the component page when you already know which one you need.

- [Waiting](patterns/waiting.md) — Skeleton, Spinner, ProgressBar or Button's `loading` state:
  which one, based on what you actually know about what's coming.
- [Nothing to show](patterns/nothing-to-show.md) — EmptyState, Banner, or omitting the section
  entirely.
- [Telling the user something happened](patterns/telling-the-user-something-happened.md) — Toast,
  Banner or Dialog, by interrupt cost.
