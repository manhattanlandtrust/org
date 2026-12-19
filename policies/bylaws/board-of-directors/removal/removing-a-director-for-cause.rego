# METADATA
# title: "Removing a Director for cause"
# description: >-
#   A Director is removed only for a reason given ahead,
#   at a meeting most of the Board attends, with a chance to answer.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#removing-a-director-for-cause"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "removing-a-director-for-cause"
#     title: "Removing a Director for cause"
#     comments: "file://./comments.md#removing-a-director-for-cause"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Board of Directors"
#     action: "remove a Director for cause"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Directors voting to remove"
#       - id: "in-office"
#         type: "number"
#         label: "the number of Directors in office"
#       - id: "present"
#         type: "number"
#         label: "the number of Directors present"
#       - id: "entire-body"
#         type: "number"
#         label: "the number of Directors on the entire Board"
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the certified letter giving notice
#           and the cause, and the meeting"
#         unit: "days"
#       - id: "heard"
#         type: "yes-no"
#         label: "the Director could answer the charges,
#           with witnesses and counsel, at a recorded meeting"
#         negative: "the Director could not answer the charges at a
#           recorded meeting"
#     requirements:
#       - id: "two-thirds"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "in-office"}}
#         reason: "It takes two-thirds of the Directors in office."
#       - id: "most-present"
#         condition:
#           match: "all"
#           tests:
#             - fact: "present"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "entire-body"}}
#         reason: "A majority of the entire Board has to be there."
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "notice-days", compare: "at-least", to: {number: 10}}
#         reason: "The Director is told of the meeting
#           and the cause by certified mail at least 10 days before."
#       - id: "heard"
#         condition: {match: "all", tests: [{fact: "heard", is: true}]}
#         reason: "The Director answers the charges,
#           with witnesses and counsel if they wish,
#           at a meeting that is recorded."
#     standard: "membership.fairgarden.org/policies/removal-from-office"
package handbook.mlt.policies["removing-a-director-for-cause"]

import rego.v1

# METADATA
# title: "Removing a Director for cause"
# description: >-
#   The Board of Directors may remove a Director for cause only
#   if all of these are true:
#
#   (a) the number of Directors voting to remove is at least two-thirds of the
#   Directors in office;
#
#   (b) the number of Directors present is more than 50% of the Directors on the
#   entire Board;
#
#   (c) the time between the certified letter giving notice and the cause,
#   and the meeting is at least 10 days;
#
#   (d) the Director could answer the charges, with witnesses and counsel,
#   at a recorded meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "votes-for"
#     - "in-office"
#     - "present"
#     - "entire-body"
#     - "notice-days"
#     - "heard"
#   standard: "membership.fairgarden.org/policies/removal-from-office"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of Directors voting to remove; a number
# in-office: the number of Directors in office; a number
# present: the number of Directors present; a number
# entire-body: the number of Directors on the entire Board; a number
# notice-days: the time between the certified letter giving notice
# and the cause, and the meeting; a number of days
# heard: whether the Director could answer the charges,
# with witnesses and counsel, at a recorded meeting; true or false
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("in-office") := input.facts["in-office"] if is_number(input.facts["in-office"])

told_fact("present") := input.facts.present if is_number(input.facts.present)

told_fact("entire-body") := input.facts["entire-body"] if is_number(input.facts["entire-body"])

told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

told_fact("heard") := input.facts.heard if is_boolean(input.facts.heard)

fact_pairs contains [id, value] if {
	some id in ["votes-for", "in-office", "present", "entire-body", "notice-days", "heard"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["votes-for", "in-office", "present", "entire-body", "notice-days", "heard"]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors voting to remove is at least two-thirds of the
#     Directors in office
met contains "two-thirds" if hundredths(facts["votes-for"]) * 3 >= 2 * hundredths(facts["in-office"])

# (b) the number of Directors present is more than 50% of the Directors on the
#     entire Board
met contains "most-present" if hundredths(facts.present) * 2 > 1 * hundredths(facts["entire-body"])

# (c) the time between the certified letter giving notice and the cause,
#     and the meeting is at least 10 days
met contains "notice" if facts["notice-days"] >= 10

# (d) the Director could answer the charges, with witnesses and counsel,
#     at a recorded meeting
met contains "heard" if facts.heard == true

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
#     "two-thirds": "It takes two-thirds of the Directors in office."
#     "most-present": "A majority of the entire Board has to be there."
#     notice: "The Director is told of the meeting
#       and the cause by certified mail at least 10 days before."
#     heard: "The Director answers the charges, with witnesses and counsel
#       if they wish, at a meeting that is recorded."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"removing-a-director-for-cause": {
		"says": "Remove a Director for cause",
		"outcome": "board",
		"label": "the Board of Directors",
		"authority": "board",
	},
}
