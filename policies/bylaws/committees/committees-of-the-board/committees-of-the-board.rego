# METADATA
# title: "Committees of the Board"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#committees-of-the-board"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "committees-of-the-board"
#     title: "Committees of the Board"
#     comments: "file://./comments.md#committees-of-the-board"
#     kind: "permission"
#     topic: "officers"
#     subject: "A committee of the Board"
#     verb: "is"
#     action: "made up as it should be"
#     facts:
#       - id: "committee-size"
#         type: "number"
#         label: "the number of its members"
#       - id: "directors-on-it"
#         type: "number"
#         label: "the number of them who are Directors"
#       - id: "elected-by-majority"
#         type: "yes-no"
#         label: "a majority of the Board created it"
#         negative: "the Board did not create it"
#     requirements:
#       - id: "three-directors"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "directors-on-it", compare: "at-least", to: {number: 3}}
#         reason: "A committee of the Board has three or more Directors."
#       - id: "all-directors"
#         condition:
#           match: "all"
#           tests:
#             - fact: "directors-on-it"
#               compare: "at-least"
#               to: {fact: "committee-size"}
#         reason: "Its members are Directors."
#       - id: "created"
#         condition:
#           match: "all"
#           tests: [{fact: "elected-by-majority", is: true}]
#         reason: "A majority of the Board creates it."
#     standard: "procedure.fairgarden.org/policies/committee-makeup"
#     setBy: ["the-boards-committees"]
#     covers: "committees"
package handbook.mlt.policies["committees-of-the-board"]

import rego.v1

# METADATA
# title: "Committees of the Board"
# description: >-
#   A committee of the Board is made up as it should be only
#   if all of these are true:
#
#   (a) the number of them who are Directors is at least 3;
#
#   (b) the number of them who are Directors is at least the number of
#   its members;
#
#   (c) a majority of the Board created it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "committee-size"
#     - "directors-on-it"
#     - "elected-by-majority"
#   standard: "procedure.fairgarden.org/policies/committee-makeup"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# committee-size: the number of its members; a number
# directors-on-it: the number of them who are Directors; a number
# elected-by-majority: whether a majority of the Board created it; true or false
told_fact("committee-size") := input.facts["committee-size"] if is_number(input.facts["committee-size"])

told_fact("directors-on-it") := input.facts["directors-on-it"] if is_number(input.facts["directors-on-it"])

told_fact("elected-by-majority") := input.facts["elected-by-majority"] if is_boolean(input.facts["elected-by-majority"])

fact_pairs contains [id, value] if {
	some id in ["committee-size", "directors-on-it", "elected-by-majority"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["committee-size", "directors-on-it", "elected-by-majority"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of them who are Directors is at least 3
met contains "three-directors" if facts["directors-on-it"] >= 3

# (b) the number of them who are Directors is at least the number of its members
met contains "all-directors" if facts["directors-on-it"] >= facts["committee-size"]

# (c) a majority of the Board created it
met contains "created" if facts["elected-by-majority"] == true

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
#     "three-directors": "A committee of the Board has three or more Directors."
#     "all-directors": "Its members are Directors."
#     created: "A majority of the Board creates it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
