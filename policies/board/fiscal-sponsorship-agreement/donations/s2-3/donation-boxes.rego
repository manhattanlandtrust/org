# METADATA
# title: "Donation boxes"
# description: >-
#   Donors know who receives what they give, as New York’s Charities Bureau
#   asks, and the money is kept safe until it is deposited.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#donation-boxes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "donation-boxes"
#     title: "Donation boxes"
#     comments: "file://./comments.md#donation-boxes"
#     kind: "permission"
#     topic: "money"
#     subject: "The garden"
#     action: "use a donation box"
#     facts:
#       - id: "portable"
#         type: "yes-no"
#         label: "it is a portable box, for an event"
#         negative: "it is a fixed box, kept in the garden"
#       - id: "labeled"
#         type: "yes-no"
#         label: "it is clearly labeled as given to “The Manhattan Land Trust
#           for the benefit of” the garden"
#         negative: "it is not labeled that way"
#       - id: "lockable"
#         type: "yes-no"
#         label: "it locks, and only authorized people, such as the President,
#           the Treasurer and the account signers, hold its keys"
#         negative: "it does not lock, or others hold its keys"
#       - id: "monitored"
#         type: "yes-no"
#         label: "it is checked regularly"
#         negative: "it is not checked regularly"
#       - id: "approved-first"
#         type: "yes-no"
#         label: "the Garden Treasurer, or another designated officer,
#           approved it first"
#         negative: "nobody approved it first"
#       - id: "supervised"
#         type: "yes-no"
#         label: "a garden member watches it the whole event"
#         negative: "nobody watches it the whole event"
#     requirements:
#       - id: "label"
#         condition: {match: "all", tests: [{fact: "labeled", is: true}]}
#         reason: "Every box is labeled “The Manhattan Land Trust for the
#           benefit of” the garden."
#       - id: "lock"
#         condition: {match: "all", tests: [{fact: "lockable", is: true}]}
#         reason: "Every box locks, and only authorized people hold its keys."
#       - id: "monitored"
#         condition: {match: "all", tests: [{fact: "monitored", is: true}]}
#         unless: {match: "all", tests: [{fact: "portable", is: true}]}
#         reason: "A fixed box is checked regularly."
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved-first", is: true}]}
#         unless: {match: "all", tests: [{fact: "portable", is: false}]}
#         reason: "A portable box at an event is approved first by the Garden
#           Treasurer or another designated officer."
#       - id: "supervised"
#         condition: {match: "all", tests: [{fact: "supervised", is: true}]}
#         unless: {match: "all", tests: [{fact: "portable", is: false}]}
#         reason: "A garden member watches a portable box the whole event,
#           and the money is locked up after."
#     standard: "donations.fairgarden.org/policies/donation-boxes"
#     bindsFollowers: true
package handbook.mlt.policies["donation-boxes"]

import rego.v1

# METADATA
# title: "Donation boxes"
# description: >-
#   The garden may use a donation box only if all of these are true:
#
#   (a) it is clearly labeled as given to “The Manhattan Land Trust for the
#   benefit of” the garden;
#
#   (b) it locks, and only authorized people, such as the President,
#   the Treasurer and the account signers, hold its keys;
#
#   (c) it is checked regularly, unless it is a portable box, for an event;
#
#   (d) the Garden Treasurer, or another designated officer, approved it first,
#   unless it is a fixed box, kept in the garden;
#
#   (e) a garden member watches it the whole event, unless it is a fixed box,
#   kept in the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "portable"
#     - "labeled"
#     - "lockable"
#     - "monitored"
#     - "approved-first"
#     - "supervised"
#   standard: "donations.fairgarden.org/policies/donation-boxes"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "donations.fairgarden.org/policies/donation-boxes"
#       - "donation-boxes"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# portable: whether it is a portable box, for an event; true or false
# labeled: whether it is clearly labeled as given to “The Manhattan Land Trust
# for the benefit of” the garden; true or false
# lockable: whether it locks, and only authorized people, such as the President,
# the Treasurer and the account signers, hold its keys; true or false
# monitored: whether it is checked regularly; true or false
# approved-first: whether the Garden Treasurer, or another designated officer,
# approved it first; true or false
# supervised: whether a garden member watches it the whole event; true or false
told_fact("portable") := input.facts.portable if is_boolean(input.facts.portable)

told_fact("labeled") := input.facts.labeled if is_boolean(input.facts.labeled)

told_fact("lockable") := input.facts.lockable if is_boolean(input.facts.lockable)

told_fact("monitored") := input.facts.monitored if is_boolean(input.facts.monitored)

told_fact("approved-first") := input.facts["approved-first"] if is_boolean(input.facts["approved-first"])

told_fact("supervised") := input.facts.supervised if is_boolean(input.facts.supervised)

fact_pairs contains [id, value] if {
	some id in ["portable", "labeled", "lockable", "monitored", "approved-first", "supervised"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["portable", "labeled", "lockable", "monitored", "approved-first", "supervised"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is clearly labeled as given to “The Manhattan Land Trust for the
#     benefit of” the garden
met contains "label" if facts.labeled == true

# (b) it locks, and only authorized people, such as the President,
#     the Treasurer and the account signers, hold its keys
met contains "lock" if facts.lockable == true

# (c) it is checked regularly, unless it is a portable box, for an event
met contains "monitored" if facts.monitored == true

# (d) the Garden Treasurer, or another designated officer, approved it first,
#     unless it is a fixed box, kept in the garden
met contains "approved" if facts["approved-first"] == true

# (e) a garden member watches it the whole event, unless it is a fixed box,
#     kept in the garden
met contains "supervised" if facts.supervised == true

# When (c) is not asked.
waived contains "monitored" if facts.portable == true

# When (d) is not asked.
waived contains "approved" if facts.portable == false

# When (e) is not asked.
waived contains "supervised" if facts.portable == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     label: "Every box is labeled “The Manhattan Land Trust for the benefit of”
#       the garden."
#     lock: "Every box locks, and only authorized people hold its keys."
#     monitored: "A fixed box is checked regularly."
#     approved: "A portable box at an event is approved first by the Garden
#       Treasurer or another designated officer."
#     supervised: "A garden member watches a portable box the whole event,
#       and the money is locked up after."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
