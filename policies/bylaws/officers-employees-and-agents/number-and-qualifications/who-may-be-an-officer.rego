# METADATA
# title: "Who may be an officer"
# description: >-
#   Officers come from the Board, keep the records apart from the chair,
#   and give others a turn.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-be-an-officer"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-be-an-officer"
#     title: "Who may be an officer"
#     comments: "file://./comments.md#who-may-be-an-officer"
#     kind: "permission"
#     topic: "officers"
#     subject: "A Director"
#     action: "be elected an officer"
#     facts:
#       - id: "is-director"
#         type: "yes-no"
#         label: "the candidate is a Director"
#         negative: "the candidate is not a Director"
#       - id: "president-and-secretary"
#         type: "yes-no"
#         label: "it would make the candidate both President and Secretary"
#         negative: "it would not make the candidate both President
#           and Secretary"
#       - id: "served-two-terms"
#         type: "yes-no"
#         label: "the candidate has just served two terms in a row in
#           this office"
#         negative: "the candidate has not just served two terms in a row in
#           this office"
#       - id: "set-aside-votes"
#         type: "number"
#         label: "the number of Directors voting to set aside the
#           two-term limit"
#       - id: "entire-body"
#         type: "number"
#         label: "the number of Directors on the entire Board"
#     requirements:
#       - id: "director"
#         condition: {match: "all", tests: [{fact: "is-director", is: true}]}
#         reason: "All officers are Directors."
#       - id: "two-offices"
#         condition:
#           match: "all"
#           tests: [{fact: "president-and-secretary", is: false}]
#         reason: "Nobody is President and Secretary at once."
#       - id: "two-terms"
#         condition:
#           match: "all"
#           tests: [{fact: "served-two-terms", is: false}]
#         unless:
#           match: "all"
#           tests:
#             - fact: "set-aside-votes"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "entire-body"}}
#         reason: "An officer serves no more than two terms in a row,
#           unless two-thirds of the Board vote to set that aside."
#     standard: "membership.fairgarden.org/policies/holding-office"
#     covers: "officers"
package handbook.mlt.policies["who-may-be-an-officer"]

import rego.v1

# METADATA
# title: "Who may be an officer"
# description: >-
#   A Director may be elected an officer only if all of these are true:
#
#   (a) the candidate is a Director;
#
#   (b) it would not make the candidate both President and Secretary;
#
#   (c) the candidate has not just served two terms in a row in this office,
#   unless the number of Directors voting to set aside the two-term limit is at
#   least two-thirds of the Directors on the entire Board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "is-director"
#     - "president-and-secretary"
#     - "served-two-terms"
#     - "set-aside-votes"
#     - "entire-body"
#   standard: "membership.fairgarden.org/policies/holding-office"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-director: whether the candidate is a Director; true or false
# president-and-secretary: whether it would make the candidate both President
# and Secretary; true or false
# served-two-terms: whether the candidate has just served two terms in a row in
# this office; true or false
# set-aside-votes: the number of Directors voting to set aside the two-term
# limit; a number
# entire-body: the number of Directors on the entire Board; a number
told_fact("is-director") := input.facts["is-director"] if is_boolean(input.facts["is-director"])

told_fact("president-and-secretary") := input.facts["president-and-secretary"] if {
	is_boolean(input.facts["president-and-secretary"])
}

told_fact("served-two-terms") := input.facts["served-two-terms"] if is_boolean(input.facts["served-two-terms"])

told_fact("set-aside-votes") := input.facts["set-aside-votes"] if is_number(input.facts["set-aside-votes"])

told_fact("entire-body") := input.facts["entire-body"] if is_number(input.facts["entire-body"])

fact_pairs contains [id, value] if {
	some id in ["is-director", "president-and-secretary", "served-two-terms", "set-aside-votes", "entire-body"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["is-director", "president-and-secretary", "served-two-terms", "set-aside-votes", "entire-body"]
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

# (a) the candidate is a Director
met contains "director" if facts["is-director"] == true

# (b) it would not make the candidate both President and Secretary
met contains "two-offices" if facts["president-and-secretary"] == false

# (c) the candidate has not just served two terms in a row in this office,
#     unless the number of Directors voting to set aside the two-term limit is
#     at least two-thirds of the Directors on the entire Board
met contains "two-terms" if facts["served-two-terms"] == false

# When (c) is not asked.
waived contains "two-terms" if hundredths(facts["set-aside-votes"]) * 3 >= 2 * hundredths(facts["entire-body"])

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
#     director: "All officers are Directors."
#     "two-offices": "Nobody is President and Secretary at once."
#     "two-terms": "An officer serves no more than two terms in a row,
#       unless two-thirds of the Board vote to set that aside."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"who-may-be-an-officer": {
		"says": "Be elected an officer",
		"outcome": "director",
		"label": "a Director",
		"authority": "position:director",
	},
}
