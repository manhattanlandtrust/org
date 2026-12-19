# METADATA
# title: "Reporting with receipts"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reporting-with-receipts"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reports-with-receipts"
#     title: "Reporting with receipts"
#     comments: "file://./comments.md#reporting-with-receipts"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s financial reporting"
#     verb: "is"
#     action: "transparent"
#     facts:
#       - id: "income-and-expenses"
#         type: "yes-no"
#         label: "it reports income and expenses"
#         negative: "it leaves some out"
#       - id: "receipts"
#         type: "yes-no"
#         label: "it includes all receipts"
#         negative: "receipts are missing"
#     requirements:
#       - id: "income-and-expenses"
#         condition:
#           match: "all"
#           tests: [{fact: "income-and-expenses", is: true}]
#         reason: "Report income and expenses."
#       - id: "receipts"
#         condition: {match: "all", tests: [{fact: "receipts", is: true}]}
#         reason: "Include all receipts."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reports-with-receipts"]

import rego.v1

# METADATA
# title: "Reporting with receipts"
# description: >-
#   A garden’s financial reporting is transparent only if all of these are true:
#
#   (a) it reports income and expenses;
#
#   (b) it includes all receipts.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "income-and-expenses"
#     - "receipts"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# income-and-expenses: whether it reports income and expenses; true or false
# receipts: whether it includes all receipts; true or false
told_fact("income-and-expenses") := input.facts["income-and-expenses"] if is_boolean(input.facts["income-and-expenses"])

told_fact("receipts") := input.facts.receipts if is_boolean(input.facts.receipts)

fact_pairs contains [id, value] if {
	some id in ["income-and-expenses", "receipts"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["income-and-expenses", "receipts"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it reports income and expenses
met contains "income-and-expenses" if facts["income-and-expenses"] == true

# (b) it includes all receipts
met contains "receipts" if facts.receipts == true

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
#     "income-and-expenses": "Report income and expenses."
#     receipts: "Include all receipts."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
