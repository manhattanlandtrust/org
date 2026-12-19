# METADATA
# title: "A report’s balance"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-reports-balance"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reports-balance"
#     title: "A report’s balance"
#     comments: "file://./comments.md#a-reports-balance"
#     kind: "permission"
#     topic: "money"
#     subject: "A quarterly report"
#     verb: "is"
#     action: "complete on the balance"
#     facts:
#       - id: "closing-balance"
#         type: "yes-no"
#         label: "it reports the closing balance on the MLT-designated account
#           at the quarter’s end"
#         negative: "it gives no balance"
#     requirements:
#       - id: "closing-balance"
#         condition:
#           match: "all"
#           tests: [{fact: "closing-balance", is: true}]
#         reason: "Report the closing balance."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reports-balance"]

import rego.v1

# METADATA
# title: "A report’s balance"
# description: >-
#   A quarterly report is complete on the balance only
#   if it reports the closing balance on the MLT-designated account at the
#   quarter’s end.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "closing-balance"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# closing-balance: whether it reports the closing balance on the MLT-designated
# account at the quarter’s end; true or false
told_fact("closing-balance") := input.facts["closing-balance"] if is_boolean(input.facts["closing-balance"])

fact_pairs contains ["closing-balance", value] if value := told_fact("closing-balance")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["closing-balance"] if not "closing-balance" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it reports the closing balance on the MLT-designated account at the
#     quarter’s end
met contains "closing-balance" if facts["closing-balance"] == true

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
#   reason_words: {"closing-balance": "Report the closing balance."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
