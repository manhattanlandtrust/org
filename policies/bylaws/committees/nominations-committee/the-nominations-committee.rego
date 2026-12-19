# METADATA
# title: "The Nominations Committee"
# description: >-
#   Gardens choose who looks for Directors, and gardeners are most of them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-nominations-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-nominations-committee"
#     title: "The Nominations Committee"
#     comments: "file://./comments.md#the-nominations-committee"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Nominations Committee"
#     verb: "is"
#     action: "made up as it should be"
#     facts:
#       - id: "committee-size"
#         type: "number"
#         label: "the number of its members"
#       - id: "members-on-it"
#         type: "number"
#         label: "the number of them who are Gardeners"
#       - id: "elected-by-majority"
#         type: "yes-no"
#         label: "the Members elected them by majority at the Annual Meeting"
#         negative: "the Members did not elect them"
#     requirements:
#       - id: "three"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "committee-size", compare: "at-least", to: {number: 3}}
#         reason: "It has at least three members."
#       - id: "seven"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "committee-size", compare: "at-most", to: {number: 7}}
#         reason: "It has no more than seven."
#       - id: "gardeners"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-on-it"
#               compare: "more-than"
#               to:
#                 share: {numerator: 1, denominator: 2, of: "committee-size"}
#         reason: "Most of its members are Gardeners."
#       - id: "elected"
#         condition:
#           match: "all"
#           tests: [{fact: "elected-by-majority", is: true}]
#         reason: "The Members elect it, by majority, at the Annual Meeting."
#     covers: "committees"
package handbook.mlt.policies["the-nominations-committee"]

import rego.v1

# METADATA
# title: "The Nominations Committee"
# description: >-
#   The Nominations Committee is made up as it should be only
#   if all of these are true:
#
#   (a) the number of its members is at least 3;
#
#   (b) the number of its members is at most 7;
#
#   (c) the number of them who are Gardeners is more than 50% of its members;
#
#   (d) the Members elected them by majority at the Annual Meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "committee-size"
#     - "members-on-it"
#     - "elected-by-majority"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# committee-size: the number of its members; a number
# members-on-it: the number of them who are Gardeners; a number
# elected-by-majority: whether the Members elected them by majority at the
# Annual Meeting; true or false
told_fact("committee-size") := input.facts["committee-size"] if is_number(input.facts["committee-size"])

told_fact("members-on-it") := input.facts["members-on-it"] if is_number(input.facts["members-on-it"])

told_fact("elected-by-majority") := input.facts["elected-by-majority"] if is_boolean(input.facts["elected-by-majority"])

fact_pairs contains [id, value] if {
	some id in ["committee-size", "members-on-it", "elected-by-majority"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["committee-size", "members-on-it", "elected-by-majority"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of its members is at least 3
met contains "three" if facts["committee-size"] >= 3

# (b) the number of its members is at most 7
met contains "seven" if facts["committee-size"] <= 7

# (c) the number of them who are Gardeners is more than 50% of its members
met contains "gardeners" if hundredths(facts["members-on-it"]) * 2 > 1 * hundredths(facts["committee-size"])

# (d) the Members elected them by majority at the Annual Meeting
met contains "elected" if facts["elected-by-majority"] == true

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
#     three: "It has at least three members."
#     seven: "It has no more than seven."
#     gardeners: "Most of its members are Gardeners."
#     elected: "The Members elect it, by majority, at the Annual Meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
