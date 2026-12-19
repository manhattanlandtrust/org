# METADATA
# title: "The Board’s make-up"
# description: "MLT is led by its gardens: most Directors are gardeners."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-boards-make-up"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-make-up"
#     title: "The Board’s make-up"
#     comments: "file://./comments.md#the-boards-make-up"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Board"
#     verb: "is"
#     action: "made up as it should be"
#     facts:
#       - id: "directors"
#         type: "number"
#         label: "the number of Directors"
#       - id: "member-directors"
#         type: "number"
#         label: "the number of Directors who are Gardeners from the
#           Member Gardens"
#     requirements:
#       - id: "fifteen"
#         condition:
#           match: "all"
#           tests: [{fact: "directors", compare: "at-most", to: {number: 15}}]
#         reason: "The Board has no more than fifteen Directors."
#       - id: "gardeners"
#         condition:
#           match: "all"
#           tests:
#             - fact: "member-directors"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "directors"}}
#         reason: "Most Directors are Gardeners from the Member Gardens."
#     standard: "membership.fairgarden.org/policies/board-makeup"
#     covers: "leading"
package handbook.mlt.policies["the-boards-make-up"]

import rego.v1

# METADATA
# title: "The Board’s make-up"
# description: >-
#   The Board is made up as it should be only if all of these are true:
#
#   (a) the number of Directors is at most 15;
#
#   (b) the number of Directors who are Gardeners from the Member Gardens is
#   more than 50% of the Directors.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "directors"
#     - "member-directors"
#   standard: "membership.fairgarden.org/policies/board-makeup"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# directors: the number of Directors; a number
# member-directors: the number of Directors who are Gardeners from the Member
# Gardens; a number
told_fact("directors") := input.facts.directors if is_number(input.facts.directors)

told_fact("member-directors") := input.facts["member-directors"] if is_number(input.facts["member-directors"])

fact_pairs contains [id, value] if {
	some id in ["directors", "member-directors"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["directors", "member-directors"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors is at most 15
met contains "fifteen" if facts.directors <= 15

# (b) the number of Directors who are Gardeners from the Member Gardens is more
#     than 50% of the Directors
met contains "gardeners" if hundredths(facts["member-directors"]) * 2 > 1 * hundredths(facts.directors)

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
#     fifteen: "The Board has no more than fifteen Directors."
#     gardeners: "Most Directors are Gardeners from the Member Gardens."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
