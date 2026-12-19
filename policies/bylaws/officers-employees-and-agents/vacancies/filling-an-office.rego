# METADATA
# title: "Filling an office"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#filling-an-office"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "filling-an-office"
#     title: "Filling an office"
#     comments: "file://./comments.md#filling-an-office"
#     kind: "permission"
#     topic: "officers"
#     subject: "Someone"
#     action: "be elected to the rest of an officer’s term"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Directors voting for them"
#       - id: "entire-body"
#         type: "number"
#         label: "the number of Directors on the entire Board"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "entire-body"}}
#         reason: "It takes a majority of the entire Board."
#     standard: "membership.fairgarden.org/policies/office-vacancies"
#     covers: "officers"
package handbook.mlt.policies["filling-an-office"]

import rego.v1

# METADATA
# title: "Filling an office"
# description: >-
#   Someone may be elected to the rest of an officer’s term only
#   if the number of Directors voting for them is more than 50% of the Directors
#   on the entire Board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "votes-for"
#     - "entire-body"
#   standard: "membership.fairgarden.org/policies/office-vacancies"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of Directors voting for them; a number
# entire-body: the number of Directors on the entire Board; a number
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("entire-body") := input.facts["entire-body"] if is_number(input.facts["entire-body"])

fact_pairs contains [id, value] if {
	some id in ["votes-for", "entire-body"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "entire-body"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors voting for them is more than 50% of the Directors
#     on the entire Board
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["entire-body"])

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
#   reason_words: {majority: "It takes a majority of the entire Board."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
