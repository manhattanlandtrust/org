# METADATA
# title: "When the Executive Committee acts"
# description: >-
#   MLT’s business does not stop when the Board cannot gather a quorum,
#   and the Executive Committee does not take the Board’s place in what is the
#   Board’s alone.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-the-executive-committee-acts"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-executive-committee-acts"
#     title: "When the Executive Committee acts"
#     comments: "file://./comments.md#when-the-executive-committee-acts"
#     kind: "permission"
#     topic: "meetings"
#     subject: "The Executive Committee"
#     action: "act for the Board"
#     facts:
#       - id: "board-without-quorum"
#         type: "yes-no"
#         label: "the Board could not meet for lack of a quorum"
#         negative: "the Board has a quorum"
#       - id: "members-present"
#         type: "number"
#         label: "the number of Executive Committee members present"
#       - id: "officers-present"
#         type: "number"
#         label: "the number of officers present"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Executive Committee members voting for it"
#       - id: "reserved"
#         type: "yes-no"
#         label: "it fills a vacancy, fixes Directors’ pay,
#           amends a resolution of the Board that says it cannot be,
#           or sends the Members something the Board has to act on first"
#         negative: "it is none of the matters kept for the Board"
#     requirements:
#       - id: "no-board"
#         condition:
#           match: "all"
#           tests: [{fact: "board-without-quorum", is: true}]
#         reason: "The Executive Committee meets in place of a Board meeting
#           that has no quorum."
#       - id: "quorum"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "members-present", compare: "at-least", to: {number: 3}}
#             - {fact: "officers-present", compare: "at-least", to: {number: 2}}
#         reason: "It takes at least three members of the Executive Committee,
#           two of them officers."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to:
#                 share: {numerator: 1, denominator: 2, of: "members-present"}
#         reason: "It takes a majority of the Executive Committee."
#       - id: "not-reserved"
#         condition: {match: "all", tests: [{fact: "reserved", is: false}]}
#         reason: "Some matters are the Board’s alone."
#     standard: "meetings.fairgarden.org/policies/executive-committee"
#     covers: "leading"
package handbook.mlt.policies["the-executive-committee-acts"]

import rego.v1

# METADATA
# title: "When the Executive Committee acts"
# description: >-
#   The Executive Committee may act for the Board only if all of these are true:
#
#   (a) the Board could not meet for lack of a quorum;
#
#   (b) all of these are true:
#         (i) the number of Executive Committee members present is at least 3;
#         (ii) the number of officers present is at least 2;
#   (c) the number of Executive Committee members voting for it is more than 50%
#   of the Executive Committee members present;
#
#   (d) it is none of the matters kept for the Board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "board-without-quorum"
#     - "members-present"
#     - "officers-present"
#     - "votes-for"
#     - "reserved"
#   standard: "meetings.fairgarden.org/policies/executive-committee"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-without-quorum: whether the Board could not meet for lack of a quorum;
# true or false
# members-present: the number of Executive Committee members present; a number
# officers-present: the number of officers present; a number
# votes-for: the number of Executive Committee members voting for it; a number
# reserved: whether it fills a vacancy, fixes Directors’ pay,
# amends a resolution of the Board that says it cannot be,
# or sends the Members something the Board has to act on first; true or false
told_fact("board-without-quorum") := input.facts["board-without-quorum"] if {
	is_boolean(input.facts["board-without-quorum"])
}

told_fact("members-present") := input.facts["members-present"] if is_number(input.facts["members-present"])

told_fact("officers-present") := input.facts["officers-present"] if is_number(input.facts["officers-present"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("reserved") := input.facts.reserved if is_boolean(input.facts.reserved)

fact_pairs contains [id, value] if {
	some id in ["board-without-quorum", "members-present", "officers-present", "votes-for", "reserved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["board-without-quorum", "members-present", "officers-present", "votes-for", "reserved"]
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

# (a) the Board could not meet for lack of a quorum
met contains "no-board" if facts["board-without-quorum"] == true

# (b) all of these are true:
#       (i) the number of Executive Committee members present is at least 3;
#       (ii) the number of officers present is at least 2
met contains "quorum" if {
	facts["members-present"] >= 3
	facts["officers-present"] >= 2
}

# (c) the number of Executive Committee members voting for it is more than 50%
#     of the Executive Committee members present
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["members-present"])

# (d) it is none of the matters kept for the Board
met contains "not-reserved" if facts.reserved == false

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
#     "no-board": "The Executive Committee meets in place of a Board meeting
#       that has no quorum."
#     quorum: "It takes at least three members of the Executive Committee,
#       two of them officers."
#     majority: "It takes a majority of the Executive Committee."
#     "not-reserved": "Some matters are the Board’s alone."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"the-executive-committee-acts": {
		"says": "Act for the Board",
		"outcome": "executive",
		"label": "the Executive Committee",
		"authority": "executive",
	},
}
