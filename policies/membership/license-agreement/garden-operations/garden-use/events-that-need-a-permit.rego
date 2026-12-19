# METADATA
# title: "Events that need a permit"
# description: >-
#   An event that needs a government permit can bring more people,
#   risk and insurance than MLT’s own policy covers, so MLT agrees to it first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#events-that-need-a-permit"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "events-that-need-a-permit"
#     title: "Events that need a permit"
#     comments: "file://./comments.md#events-that-need-a-permit"
#     kind: "permission"
#     topic: "events"
#     subject: "The garden group"
#     action: "hold an event or activity that needs a special permit from a
#       government agency"
#     facts:
#       - id: "asked-in-writing"
#         type: "yes-no"
#         label: "the group asked MLT’s Garden Operations Committee in writing"
#         negative: "the group did not ask the Garden Operations Committee
#           in writing"
#       - id: "days-ahead"
#         type: "number"
#         label: "the time between asking and the event"
#         unit: "days"
#       - id: "committee-approved"
#         type: "yes-no"
#         label: "the Garden Operations Committee approved it"
#         negative: "the Garden Operations Committee has not approved it"
#       - id: "insurance-shared"
#         type: "yes-no"
#         label: "MLT has a copy of any extra insurance the group got for it"
#         negative: "MLT does not have a copy of the extra insurance the
#           group got"
#     requirements:
#       - id: "in-writing"
#         condition:
#           match: "all"
#           tests: [{fact: "asked-in-writing", is: true}]
#         reason: "Ask MLT’s Garden Operations Committee in writing."
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "days-ahead", compare: "at-least", to: {number: 120}}
#         reason: "Ask at least 120 days before the event."
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "committee-approved", is: true}]
#         reason: "The Garden Operations Committee has to approve it before the
#           group gets its permits."
#       - id: "insurance"
#         condition:
#           match: "all"
#           tests: [{fact: "insurance-shared", is: true}]
#         reason: "Give MLT a copy of any extra insurance you got for it."
#     standard: "events.fairgarden.org/policies/permits"
#     bindsFollowers: true
package handbook.mlt.policies["events-that-need-a-permit"]

import rego.v1

# METADATA
# title: "Events that need a permit"
# description: >-
#   The garden group may hold an event or activity
#   that needs a special permit from a government agency only
#   if all of these are true:
#
#   (a) the group asked MLT’s Garden Operations Committee in writing;
#
#   (b) the time between asking and the event is at least 120 days;
#
#   (c) the Garden Operations Committee approved it;
#
#   (d) MLT has a copy of any extra insurance the group got for it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "asked-in-writing"
#     - "days-ahead"
#     - "committee-approved"
#     - "insurance-shared"
#   standard: "events.fairgarden.org/policies/permits"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "events.fairgarden.org/policies/permits"
#       - "events-that-need-a-permit"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# asked-in-writing: whether the group asked MLT’s Garden Operations Committee in
# writing; true or false
# days-ahead: the time between asking and the event; a number of days
# committee-approved: whether the Garden Operations Committee approved it;
# true or false
# insurance-shared: whether MLT has a copy of any extra insurance the group got
# for it; true or false
told_fact("asked-in-writing") := input.facts["asked-in-writing"] if is_boolean(input.facts["asked-in-writing"])

told_fact("days-ahead") := input.facts["days-ahead"] if is_number(input.facts["days-ahead"])

told_fact("committee-approved") := input.facts["committee-approved"] if is_boolean(input.facts["committee-approved"])

told_fact("insurance-shared") := input.facts["insurance-shared"] if is_boolean(input.facts["insurance-shared"])

fact_pairs contains [id, value] if {
	some id in ["asked-in-writing", "days-ahead", "committee-approved", "insurance-shared"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["asked-in-writing", "days-ahead", "committee-approved", "insurance-shared"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the group asked MLT’s Garden Operations Committee in writing
met contains "in-writing" if facts["asked-in-writing"] == true

# (b) the time between asking and the event is at least 120 days
met contains "in-time" if facts["days-ahead"] >= 120

# (c) the Garden Operations Committee approved it
met contains "approved" if facts["committee-approved"] == true

# (d) MLT has a copy of any extra insurance the group got for it
met contains "insurance" if facts["insurance-shared"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "in-writing": "Ask MLT’s Garden Operations Committee in writing."
#     "in-time": "Ask at least 120 days before the event."
#     approved: "The Garden Operations Committee has to approve it before the
#       group gets its permits."
#     insurance: "Give MLT a copy of any extra insurance you got for it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
