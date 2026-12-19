# METADATA
# title: "Preparing a budget"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#preparing-a-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-preparing-a-budget"
#     title: "Preparing a budget"
#     comments: "file://./comments.md#preparing-a-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "A draft budget"
#     verb: "is"
#     action: "prepared as it should be"
#     facts:
#       - id: "organized"
#         type: "yes-no"
#         label: "it is organized in a spreadsheet or budgeting software,
#           each category labeled"
#         negative: "it is loose notes"
#     requirements:
#       - id: "organized"
#         condition: {match: "all", tests: [{fact: "organized", is: true}]}
#         reason: "Organize and label it."
#     bindsFollowers: true
package handbook.mlt.policies["garden-preparing-a-budget"]

import rego.v1

# METADATA
# title: "Preparing a budget"
# description: >-
#   A draft budget is prepared as it should be only
#   if it is organized in a spreadsheet or budgeting software,
#   each category labeled.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "organized"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# organized: whether it is organized in a spreadsheet or budgeting software,
# each category labeled; true or false
told_fact("organized") := input.facts.organized if is_boolean(input.facts.organized)

fact_pairs contains ["organized", value] if value := told_fact("organized")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["organized"] if not "organized" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is organized in a spreadsheet or budgeting software,
#     each category labeled
met contains "organized" if facts.organized == true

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
#   reason_words: {organized: "Organize and label it."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
