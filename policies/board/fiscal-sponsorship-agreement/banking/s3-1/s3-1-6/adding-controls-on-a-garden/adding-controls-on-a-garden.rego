# METADATA
# title: "Adding controls on a garden"
# description: >-
#   MLT answers for every dollar it holds for a garden,
#   and watches more closely where something is wrong.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#adding-controls-on-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "adding-controls-on-a-garden"
#     title: "Adding controls on a garden"
#     comments: "file://./comments.md#adding-controls-on-a-garden"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "add reporting requirements, or require its written approval first
#       for some of a garden’s transactions"
#     facts:
#       - id: "compliance-issue"
#         type: "yes-no"
#         label: "MLT has found a compliance issue"
#         negative: "MLT has found no compliance issue"
#       - id: "suspected-misuse"
#         type: "yes-no"
#         label: "MLT suspects misuse"
#         negative: "MLT suspects no misuse"
#     requirements:
#       - id: "cause"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "compliance-issue", is: true}
#             - {fact: "suspected-misuse", is: true}
#         reason: "MLT adds controls where it finds a compliance issue
#           or suspects misuse."
#     standard: "finances.fairgarden.org/policies/additional-controls"
#     bindsFollowers: true
package handbook.mlt.policies["adding-controls-on-a-garden"]

import rego.v1

# METADATA
# title: "Adding controls on a garden"
# description: >-
#   MLT may add reporting requirements, or require its written approval first
#   for some of a garden’s transactions only if at least one of these is true:
#     (i) MLT has found a compliance issue;
#     (ii) MLT suspects misuse.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "compliance-issue"
#     - "suspected-misuse"
#   standard: "finances.fairgarden.org/policies/additional-controls"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/additional-controls"
#       - "adding-controls-on-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# compliance-issue: whether MLT has found a compliance issue; true or false
# suspected-misuse: whether MLT suspects misuse; true or false
told_fact("compliance-issue") := input.facts["compliance-issue"] if is_boolean(input.facts["compliance-issue"])

told_fact("suspected-misuse") := input.facts["suspected-misuse"] if is_boolean(input.facts["suspected-misuse"])

fact_pairs contains [id, value] if {
	some id in ["compliance-issue", "suspected-misuse"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["compliance-issue", "suspected-misuse"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) MLT has found a compliance issue;
#       (ii) MLT suspects misuse
met contains "cause" if facts["compliance-issue"] == true

met contains "cause" if facts["suspected-misuse"] == true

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
#     cause: "MLT adds controls where it finds a compliance issue
#       or suspects misuse."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
