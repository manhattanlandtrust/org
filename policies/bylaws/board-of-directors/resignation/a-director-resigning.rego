# METADATA
# title: "A Director resigning"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-director-resigning"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-director-resigning"
#     title: "A Director resigning"
#     comments: "file://./comments.md#a-director-resigning"
#     kind: "permission"
#     topic: "officers"
#     subject: "A Director’s resignation"
#     verb: "is"
#     action: "in effect"
#     facts:
#       - id: "in-writing"
#         type: "yes-no"
#         label: "the Director resigned in writing"
#         negative: "the Director did not resign in writing"
#     requirements:
#       - id: "written"
#         condition: {match: "all", tests: [{fact: "in-writing", is: true}]}
#         reason: "A Director resigns in writing."
#     standard: "membership.fairgarden.org/policies/resignation"
package handbook.mlt.policies["a-director-resigning"]

import rego.v1

# METADATA
# title: "A Director resigning"
# description: >-
#   A Director’s resignation is in effect only if the Director resigned
#   in writing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "in-writing"
#   standard: "membership.fairgarden.org/policies/resignation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-writing: whether the Director resigned in writing; true or false
told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

fact_pairs contains ["in-writing", value] if value := told_fact("in-writing")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["in-writing"] if not "in-writing" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Director resigned in writing
met contains "written" if facts["in-writing"] == true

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
#   reason_words: {written: "A Director resigns in writing."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
