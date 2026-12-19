# METADATA
# title: "Filling a vacancy on the Board"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#filling-a-vacancy-on-the-board"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "filling-a-board-vacancy"
#     title: "Filling a vacancy on the Board"
#     comments: "file://./comments.md#filling-a-vacancy-on-the-board"
#     kind: "permission"
#     topic: "officers"
#     subject: "Someone"
#     action: "fill a vacancy on the Board"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Directors voting for them"
#       - id: "in-office"
#         type: "number"
#         label: "the number of Directors in office"
#       - id: "can-represent"
#         type: "yes-no"
#         label: "they can be expected to represent MLT’s interests"
#         negative: "they cannot be expected to represent MLT’s interests"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "in-office"}}
#         reason: "A majority of the Directors in office fills a vacancy."
#       - id: "represents"
#         condition: {match: "all", tests: [{fact: "can-represent", is: true}]}
#         reason: "Whoever fills it can be expected to represent
#           MLT’s interests."
#     standard: "membership.fairgarden.org/policies/vacancies"
#     covers: "electing"
package handbook.mlt.policies["filling-a-board-vacancy"]

import rego.v1

# METADATA
# title: "Filling a vacancy on the Board"
# description: >-
#   Someone may fill a vacancy on the Board only if all of these are true:
#
#   (a) the number of Directors voting for them is more than 50% of the
#   Directors in office;
#
#   (b) they can be expected to represent MLT’s interests.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "votes-for"
#     - "in-office"
#     - "can-represent"
#   standard: "membership.fairgarden.org/policies/vacancies"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of Directors voting for them; a number
# in-office: the number of Directors in office; a number
# can-represent: whether they can be expected to represent MLT’s interests;
# true or false
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("in-office") := input.facts["in-office"] if is_number(input.facts["in-office"])

told_fact("can-represent") := input.facts["can-represent"] if is_boolean(input.facts["can-represent"])

fact_pairs contains [id, value] if {
	some id in ["votes-for", "in-office", "can-represent"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "in-office", "can-represent"]; not id in told]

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
#     in office
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["in-office"])

# (b) they can be expected to represent MLT’s interests
met contains "represents" if facts["can-represent"] == true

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
#     majority: "A majority of the Directors in office fills a vacancy."
#     represents: "Whoever fills it can be expected to represent
#       MLT’s interests."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
