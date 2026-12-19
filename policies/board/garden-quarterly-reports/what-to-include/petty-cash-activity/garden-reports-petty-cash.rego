# METADATA
# title: "A report’s petty cash"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-reports-petty-cash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reports-petty-cash"
#     title: "A report’s petty cash"
#     comments: "file://./comments.md#a-reports-petty-cash"
#     kind: "permission"
#     topic: "money"
#     subject: "A quarterly report"
#     verb: "is"
#     action: "complete on petty cash"
#     facts:
#       - id: "keeps-petty-cash"
#         type: "yes-no"
#         label: "the garden keeps petty cash"
#         negative: "the garden keeps none"
#       - id: "petty-cash-reported"
#         type: "yes-no"
#         label: "it gives the opening balance, each expenditure with receipts,
#           replenishments, and the ending balance"
#         negative: "its petty cash is left out"
#     requirements:
#       - id: "reported"
#         condition:
#           match: "all"
#           tests: [{fact: "petty-cash-reported", is: true}]
#         unless: {match: "all", tests: [{fact: "keeps-petty-cash", is: false}]}
#         reason: "Report petty cash activity, if applicable."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reports-petty-cash"]

import rego.v1

# METADATA
# title: "A report’s petty cash"
# description: >-
#   A quarterly report is complete on petty cash only
#   if it gives the opening balance, each expenditure with receipts,
#   replenishments, and the ending balance, unless the garden keeps none.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "keeps-petty-cash"
#     - "petty-cash-reported"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# keeps-petty-cash: whether the garden keeps petty cash; true or false
# petty-cash-reported: whether it gives the opening balance,
# each expenditure with receipts, replenishments, and the ending balance;
# true or false
told_fact("keeps-petty-cash") := input.facts["keeps-petty-cash"] if is_boolean(input.facts["keeps-petty-cash"])

told_fact("petty-cash-reported") := input.facts["petty-cash-reported"] if is_boolean(input.facts["petty-cash-reported"])

fact_pairs contains [id, value] if {
	some id in ["keeps-petty-cash", "petty-cash-reported"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["keeps-petty-cash", "petty-cash-reported"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it gives the opening balance, each expenditure with receipts,
#     replenishments, and the ending balance, unless the garden keeps none
met contains "reported" if facts["petty-cash-reported"] == true

# When (a) is not asked.
waived contains "reported" if facts["keeps-petty-cash"] == false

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
#   reason_words: {reported: "Report petty cash activity, if applicable."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
