# METADATA
# title: "Refilling petty cash"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#refilling-petty-cash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-refilling-petty-cash"
#     title: "Refilling petty cash"
#     comments: "file://./comments.md#refilling-petty-cash"
#     kind: "permission"
#     topic: "money"
#     subject: "Petty cash"
#     action: "be refilled"
#     facts:
#       - id: "log-reviewed"
#         type: "yes-no"
#         label: "someone the garden named, such as the Treasurer
#           or finance committee, checked the ledger and receipts"
#         negative: "nobody has checked the ledger and receipts"
#       - id: "by-check"
#         type: "yes-no"
#         label: "it is refilled by a check co-signed as the agreement asks,
#           or through a check request to MLT"
#         negative: "it is not refilled by a check"
#     requirements:
#       - id: "reviewed"
#         condition: {match: "all", tests: [{fact: "log-reviewed", is: true}]}
#         reason: "The custodian hands in the ledger
#           and receipts to be checked first."
#       - id: "check"
#         condition: {match: "all", tests: [{fact: "by-check", is: true}]}
#         reason: "Petty cash is refilled by check,
#           never by a debit card’s cash back or an ATM."
#     standard: "finances.fairgarden.org/policies/petty-cash-refills"
#     bindsFollowers: true
package handbook.mlt.policies["garden-refilling-petty-cash"]

import rego.v1

# METADATA
# title: "Refilling petty cash"
# description: >-
#   Petty cash may be refilled only if all of these are true:
#
#   (a) someone the garden named, such as the Treasurer or finance committee,
#   checked the ledger and receipts;
#
#   (b) it is refilled by a check co-signed as the agreement asks,
#   or through a check request to MLT.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "log-reviewed"
#     - "by-check"
#   standard: "finances.fairgarden.org/policies/petty-cash-refills"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# log-reviewed: whether someone the garden named,
# such as the Treasurer or finance committee, checked the ledger and receipts;
# true or false
# by-check: whether it is refilled by a check co-signed as the agreement asks,
# or through a check request to MLT; true or false
told_fact("log-reviewed") := input.facts["log-reviewed"] if is_boolean(input.facts["log-reviewed"])

told_fact("by-check") := input.facts["by-check"] if is_boolean(input.facts["by-check"])

fact_pairs contains [id, value] if {
	some id in ["log-reviewed", "by-check"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["log-reviewed", "by-check"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) someone the garden named, such as the Treasurer or finance committee,
#     checked the ledger and receipts
met contains "reviewed" if facts["log-reviewed"] == true

# (b) it is refilled by a check co-signed as the agreement asks,
#     or through a check request to MLT
met contains "check" if facts["by-check"] == true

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
#     reviewed: "The custodian hands in the ledger
#       and receipts to be checked first."
#     check: "Petty cash is refilled by check, never by a debit card’s cash back
#       or an ATM."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
