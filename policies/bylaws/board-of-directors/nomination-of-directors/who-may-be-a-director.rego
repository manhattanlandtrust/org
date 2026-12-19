# METADATA
# title: "Who may be a Director"
# description: >-
#   The Board is mostly gardeners, and gives others a turn:
#   a Director serves two terms in a row at most,
#   unless the Members want them to stay.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-be-a-director"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-be-a-director"
#     title: "Who may be a Director"
#     comments: "file://./comments.md#who-may-be-a-director"
#     kind: "permission"
#     topic: "officers"
#     subject: "A candidate"
#     action: "be a Director"
#     facts:
#       - id: "candidate-age"
#         type: "number"
#         label: "the candidate’s age"
#         unit: "years"
#       - id: "is-representative"
#         type: "yes-no"
#         label: "the candidate is a Representative
#           or Alternate of a Member Garden"
#         negative: "the candidate is not a Representative
#           or Alternate of a Member Garden"
#       - id: "served-two-terms"
#         type: "yes-no"
#         label: "the candidate has just served two terms in a row as
#           a Director"
#         negative: "the candidate has not just served two terms in a row as
#           a Director"
#       - id: "set-aside-votes"
#         type: "number"
#         label: "the number of Member Gardens voting to set aside the
#           two-term limit"
#       - id: "all-members"
#         type: "number"
#         label: "the number of Member Gardens"
#       - id: "meets-additional-qualifications"
#         type: "yes-no"
#         label: "the candidate meets the Board’s additional qualifications"
#         negative: "the candidate does not meet the Board’s
#           additional qualifications"
#         policy: "the-boards-qualifications-for-directors"
#     requirements:
#       - id: "adult"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "candidate-age", compare: "at-least", to: {number: 18}}
#         reason: "Each Director is at least 18 years old."
#       - id: "not-a-representative"
#         condition:
#           match: "all"
#           tests: [{fact: "is-representative", is: false}]
#         reason: "A gardener cannot be a Representative or Alternate
#           and a Director at once."
#       - id: "two-terms"
#         condition:
#           match: "all"
#           tests: [{fact: "served-two-terms", is: false}]
#         unless:
#           match: "all"
#           tests:
#             - fact: "set-aside-votes"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "all-members"}}
#         reason: "A Director serves no more than two terms in a row,
#           unless two-thirds of the whole Membership Body vote to set
#           that aside. A Director can come back after a year away."
#       - id: "meets-additional-qualifications"
#         condition:
#           match: "all"
#           tests: [{fact: "meets-additional-qualifications", is: true}]
#         reason: "The Board may set more, which have to be met too."
#     standard: "membership.fairgarden.org/policies/directorship"
#     setBy: ["the-boards-qualifications-for-directors"]
#     covers: "electing"
package handbook.mlt.policies["who-may-be-a-director"]

import data.handbook.mlt.policies["the-boards-qualifications-for-directors"] as the_boards_qualifications_for_directors
import rego.v1

# METADATA
# title: "Who may be a Director"
# description: >-
#   A candidate may be a Director only if all of these are true:
#
#   (a) the candidate’s age is at least 18 years;
#
#   (b) the candidate is not a Representative or Alternate of a Member Garden;
#
#   (c) the candidate has not just served two terms in a row as a Director,
#   unless the number of Member Gardens voting to set aside the two-term limit
#   is at least two-thirds of the Member Gardens;
#
#   (d) the candidate meets the Board’s additional qualifications.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "candidate-age"
#     - "is-representative"
#     - "served-two-terms"
#     - "set-aside-votes"
#     - "all-members"
#     - "meets-additional-qualifications"
#   answered_by:
#     meets-additional-qualifications: "the-boards-qualifications-for-directors"
#   standard: "membership.fairgarden.org/policies/directorship"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# candidate-age: the candidate’s age; a number of years
# is-representative: whether the candidate is a Representative
# or Alternate of a Member Garden; true or false
# served-two-terms: whether the candidate has just served two terms in a row as
# a Director; true or false
# set-aside-votes: the number of Member Gardens voting to set aside the two-term
# limit; a number
# all-members: the number of Member Gardens; a number
# meets-additional-qualifications: whether the candidate meets the Board’s
# additional qualifications; true or false
told_fact("candidate-age") := input.facts["candidate-age"] if is_number(input.facts["candidate-age"])

told_fact("is-representative") := input.facts["is-representative"] if is_boolean(input.facts["is-representative"])

told_fact("served-two-terms") := input.facts["served-two-terms"] if is_boolean(input.facts["served-two-terms"])

told_fact("set-aside-votes") := input.facts["set-aside-votes"] if is_number(input.facts["set-aside-votes"])

told_fact("all-members") := input.facts["all-members"] if is_number(input.facts["all-members"])

told_fact("meets-additional-qualifications") := input.facts["meets-additional-qualifications"] if {
	is_boolean(input.facts["meets-additional-qualifications"])
}

fact_pairs contains [id, value] if {
	some id in [
		"candidate-age",
		"is-representative",
		"served-two-terms",
		"set-aside-votes",
		"all-members",
		"meets-additional-qualifications",
	]
	value := told_fact(id)
}

# Not told: what the-boards-qualifications-for-directors answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["meets-additional-qualifications", the_boards_qualifications_for_directors.decision.allow] if {
	not told_yes_no("meets-additional-qualifications")
	count(the_boards_qualifications_for_directors.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"candidate-age",
		"is-representative",
		"served-two-terms",
		"set-aside-votes",
		"all-members",
		"meets-additional-qualifications",
	]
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

# (a) the candidate’s age is at least 18 years
met contains "adult" if facts["candidate-age"] >= 18

# (b) the candidate is not a Representative or Alternate of a Member Garden
met contains "not-a-representative" if facts["is-representative"] == false

# (c) the candidate has not just served two terms in a row as a Director,
#     unless the number of Member Gardens voting to set aside the two-term limit
#     is at least two-thirds of the Member Gardens
met contains "two-terms" if facts["served-two-terms"] == false

# (d) the candidate meets the Board’s additional qualifications
met contains "meets-additional-qualifications" if facts["meets-additional-qualifications"] == true

# When (c) is not asked.
waived contains "two-terms" if hundredths(facts["set-aside-votes"]) * 3 >= 2 * hundredths(facts["all-members"])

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
#     adult: "Each Director is at least 18 years old."
#     "not-a-representative": "A gardener cannot be a Representative
#       or Alternate and a Director at once."
#     "two-terms": "A Director serves no more than two terms in a row,
#       unless two-thirds of the whole Membership Body vote to set that aside.
#       A Director can come back after a year away."
#     "meets-additional-qualifications": "The Board may set more,
#       which have to be met too."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
