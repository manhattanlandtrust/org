# METADATA
# title: "A financial controls form in effect"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-financial-controls-form-in-effect"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-financial-controls-form-in-effect"
#     title: "A financial controls form in effect"
#     comments: "file://./comments.md#a-financial-controls-form-in-effect"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s Financial Controls Form"
#     verb: "is"
#     action: "in effect"
#     facts:
#       - id: "mlts-record"
#         type: "yes-no"
#         label: "it is MLT’s current internal record for the garden"
#         negative: "it is an old or unofficial copy"
#     requirements:
#       - id: "mlts-record"
#         condition: {match: "all", tests: [{fact: "mlts-record", is: true}]}
#         reason: "It is MLT’s internal record, and needs no Garden signature."
#     bindsFollowers: true
package handbook.mlt.policies["a-financial-controls-form-in-effect"]

import rego.v1

# METADATA
# title: "A financial controls form in effect"
# description: >-
#   A garden’s Financial Controls Form is in effect only
#   if it is MLT’s current internal record for the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "mlts-record"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# mlts-record: whether it is MLT’s current internal record for the garden;
# true or false
told_fact("mlts-record") := input.facts["mlts-record"] if is_boolean(input.facts["mlts-record"])

fact_pairs contains ["mlts-record", value] if value := told_fact("mlts-record")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["mlts-record"] if not "mlts-record" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is MLT’s current internal record for the garden
met contains "mlts-record" if facts["mlts-record"] == true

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
#     "mlts-record": "It is MLT’s internal record,
#       and needs no Garden signature."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
