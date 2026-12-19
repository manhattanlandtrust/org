# METADATA
# title: "The petty cash custodian"
# description: >-
#   One person answers to MLT for the cash, so it is never nobody’s.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-petty-cash-custodian"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-petty-cash-custodian"
#     title: "The petty cash custodian"
#     comments: "file://./comments.md#the-petty-cash-custodian"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s petty cash"
#     verb: "is"
#     action: "accounted for"
#     facts:
#       - id: "custodian-recorded"
#         type: "yes-no"
#         label: "the garden has recorded its custodian, usually its Treasurer"
#         negative: "the garden has recorded no custodian"
#       - id: "days-since-reconciled"
#         type: "number"
#         label: "the time since the ledger was last reconciled with the cash"
#         unit: "days"
#     requirements:
#       - id: "custodian"
#         condition:
#           match: "all"
#           tests: [{fact: "custodian-recorded", is: true}]
#         reason: "Record who the custodian is: they answer to MLT for
#           the fund."
#       - id: "reconciled"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-since-reconciled"
#               compare: "at-most"
#               to: {number: 92}
#         reason: "Reconcile the ledger with the cash at least every quarter."
#     standard: "finances.fairgarden.org/policies/petty-cash-ledger"
#     bindsFollowers: true
package handbook.mlt.policies["garden-petty-cash-custodian"]

import rego.v1

# METADATA
# title: "The petty cash custodian"
# description: >-
#   A garden’s petty cash is accounted for only if all of these are true:
#
#   (a) the garden has recorded its custodian, usually its Treasurer;
#
#   (b) the time since the ledger was last reconciled with the cash is at most
#   92 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "custodian-recorded"
#     - "days-since-reconciled"
#   standard: "finances.fairgarden.org/policies/petty-cash-ledger"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# custodian-recorded: whether the garden has recorded its custodian,
# usually its Treasurer; true or false
# days-since-reconciled: the time since the ledger was last reconciled with the
# cash; a number of days
told_fact("custodian-recorded") := input.facts["custodian-recorded"] if is_boolean(input.facts["custodian-recorded"])

told_fact("days-since-reconciled") := input.facts["days-since-reconciled"] if {
	is_number(input.facts["days-since-reconciled"])
}

fact_pairs contains [id, value] if {
	some id in ["custodian-recorded", "days-since-reconciled"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["custodian-recorded", "days-since-reconciled"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden has recorded its custodian, usually its Treasurer
met contains "custodian" if facts["custodian-recorded"] == true

# (b) the time since the ledger was last reconciled with the cash is at most
#     92 days
met contains "reconciled" if facts["days-since-reconciled"] <= 92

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
#     custodian: "Record who the custodian is: they answer to MLT for the fund."
#     reconciled: "Reconcile the ledger with the cash at least every quarter."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
