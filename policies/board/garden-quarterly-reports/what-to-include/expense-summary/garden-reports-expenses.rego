# METADATA
# title: "A report’s expenses"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-reports-expenses"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reports-expenses"
#     title: "A report’s expenses"
#     comments: "file://./comments.md#a-reports-expenses"
#     kind: "permission"
#     topic: "money"
#     subject: "A quarterly report’s expense summary"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "itemized"
#         type: "yes-no"
#         label: "each expense is itemized with its date, amount,
#           category and purpose"
#         negative: "expenses are lumped together"
#       - id: "receipts"
#         type: "yes-no"
#         label: "every receipt is attached"
#         negative: "receipts are missing"
#     requirements:
#       - id: "itemized"
#         condition: {match: "all", tests: [{fact: "itemized", is: true}]}
#         reason: "Itemize each expense."
#       - id: "receipts"
#         condition: {match: "all", tests: [{fact: "receipts", is: true}]}
#         reason: "Attach every receipt."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reports-expenses"]

import rego.v1

# METADATA
# title: "A report’s expenses"
# description: >-
#   A quarterly report’s expense summary is complete only
#   if all of these are true:
#
#   (a) each expense is itemized with its date, amount, category and purpose;
#
#   (b) every receipt is attached.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "itemized"
#     - "receipts"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# itemized: whether each expense is itemized with its date, amount,
# category and purpose; true or false
# receipts: whether every receipt is attached; true or false
told_fact("itemized") := input.facts.itemized if is_boolean(input.facts.itemized)

told_fact("receipts") := input.facts.receipts if is_boolean(input.facts.receipts)

fact_pairs contains [id, value] if {
	some id in ["itemized", "receipts"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["itemized", "receipts"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) each expense is itemized with its date, amount, category and purpose
met contains "itemized" if facts.itemized == true

# (b) every receipt is attached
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
#     itemized: "Itemize each expense."
#     receipts: "Attach every receipt."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
