# METADATA
# title: "A quorum of the Board"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quorum-of-the-board"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-quorum-of-the-board"
#     title: "A quorum of the Board"
#     comments: "file://./comments.md#a-quorum-of-the-board"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A Board meeting"
#     verb: "is"
#     action: "quorate"
#     facts:
#       - id: "present"
#         type: "number"
#         label: "the number of Directors present"
#       - id: "entire-body"
#         type: "number"
#         label: "the number of Directors on the entire Board"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "present"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "entire-body"}}
#         reason: "A majority of the entire Board makes a quorum."
#     standard: "meetings.fairgarden.org/policies/board-quorum"
#     covers: "leading"
package handbook.mlt.policies["a-quorum-of-the-board"]

import rego.v1

# METADATA
# title: "A quorum of the Board"
# description: >-
#   A Board meeting is quorate only if the number of Directors present is more
#   than 50% of the Directors on the entire Board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "present"
#     - "entire-body"
#   standard: "meetings.fairgarden.org/policies/board-quorum"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# present: the number of Directors present; a number
# entire-body: the number of Directors on the entire Board; a number
told_fact("present") := input.facts.present if is_number(input.facts.present)

told_fact("entire-body") := input.facts["entire-body"] if is_number(input.facts["entire-body"])

fact_pairs contains [id, value] if {
	some id in ["present", "entire-body"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["present", "entire-body"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors present is more than 50% of the Directors on the
#     entire Board
met contains "majority" if hundredths(facts.present) * 2 > 1 * hundredths(facts["entire-body"])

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
#   reason_words: {majority: "A majority of the entire Board makes a quorum."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
