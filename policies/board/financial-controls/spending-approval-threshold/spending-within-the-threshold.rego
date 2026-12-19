# METADATA
# title: "Spending within the threshold"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#spending-within-the-threshold"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "spending-within-the-threshold"
#     title: "Spending within the threshold"
#     comments: "file://./comments.md#spending-within-the-threshold"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s expense"
#     action: "be paid without separate written approval from MLT"
#     facts:
#       - id: "under-option-a"
#         type: "yes-no"
#         label: "the garden has a sub-account"
#         negative: "the garden is under Option B"
#       - id: "threshold-set"
#         type: "yes-no"
#         label: "the form sets a threshold"
#         negative: "the form sets no threshold"
#       - id: "within-threshold"
#         type: "yes-no"
#         label: "it is within the threshold"
#         negative: "it is over the threshold"
#     requirements:
#       - id: "option-a"
#         condition: {match: "all", tests: [{fact: "under-option-a", is: true}]}
#         reason: "Under Option B, every expense goes to MLT."
#       - id: "threshold"
#         condition:
#           match: "all"
#           tests: [{fact: "within-threshold", is: true}]
#         unless: {match: "all", tests: [{fact: "threshold-set", is: false}]}
#         reason: "Expenses over the threshold need MLT’s prior approval."
#     bindsFollowers: true
package handbook.mlt.policies["spending-within-the-threshold"]

import rego.v1

# METADATA
# title: "Spending within the threshold"
# description: >-
#   A garden’s expense may be paid without separate written approval from MLT
#   only if all of these are true:
#
#   (a) the garden has a sub-account;
#
#   (b) it is within the threshold, unless the form sets no threshold.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "under-option-a"
#     - "threshold-set"
#     - "within-threshold"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# under-option-a: whether the garden has a sub-account; true or false
# threshold-set: whether the form sets a threshold; true or false
# within-threshold: whether it is within the threshold; true or false
told_fact("under-option-a") := input.facts["under-option-a"] if is_boolean(input.facts["under-option-a"])

told_fact("threshold-set") := input.facts["threshold-set"] if is_boolean(input.facts["threshold-set"])

told_fact("within-threshold") := input.facts["within-threshold"] if is_boolean(input.facts["within-threshold"])

fact_pairs contains [id, value] if {
	some id in ["under-option-a", "threshold-set", "within-threshold"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["under-option-a", "threshold-set", "within-threshold"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden has a sub-account
met contains "option-a" if facts["under-option-a"] == true

# (b) it is within the threshold, unless the form sets no threshold
met contains "threshold" if facts["within-threshold"] == true

# When (b) is not asked.
waived contains "threshold" if facts["threshold-set"] == false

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
#     "option-a": "Under Option B, every expense goes to MLT."
#     threshold: "Expenses over the threshold need MLT’s prior approval."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
