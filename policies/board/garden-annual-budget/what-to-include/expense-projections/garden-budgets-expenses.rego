# METADATA
# title: "A budget’s expenses"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-budgets-expenses"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budgets-expenses"
#     title: "A budget’s expenses"
#     comments: "file://./comments.md#a-budgets-expenses"
#     kind: "permission"
#     topic: "money"
#     subject: "A budget’s expense projections"
#     verb: "are"
#     action: "complete"
#     facts:
#       - id: "categorized"
#         type: "yes-no"
#         label: "they are broken down by category"
#         negative: "they are one lump sum"
#     requirements:
#       - id: "categorized"
#         condition: {match: "all", tests: [{fact: "categorized", is: true}]}
#         reason: "Break expenses down by category."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budgets-expenses"]

import rego.v1

# METADATA
# title: "A budget’s expenses"
# description: >-
#   A budget’s expense projections are complete only
#   if they are broken down by category.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "categorized"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# categorized: whether they are broken down by category; true or false
told_fact("categorized") := input.facts.categorized if is_boolean(input.facts.categorized)

fact_pairs contains ["categorized", value] if value := told_fact("categorized")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["categorized"] if not "categorized" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are broken down by category
met contains "categorized" if facts.categorized == true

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
#   reason_words: {categorized: "Break expenses down by category."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
