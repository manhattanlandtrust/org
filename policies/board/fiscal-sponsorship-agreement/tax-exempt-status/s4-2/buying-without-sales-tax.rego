# METADATA
# title: "Buying without sales tax"
# description: >-
#   MLT’s tax exemptions are MLT’s own, and are only ever used by MLT.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#buying-without-sales-tax"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "buying-without-sales-tax"
#     title: "Buying without sales tax"
#     comments: "file://./comments.md#buying-without-sales-tax"
#     kind: "permission"
#     topic: "money"
#     subject: "A purchase for the garden"
#     action: "be made without sales tax"
#     facts:
#       - id: "sponsor-orders"
#         type: "yes-no"
#         label: "MLT places the order itself"
#         negative: "the garden places the order"
#       - id: "days-ahead"
#         type: "number"
#         label: "the time between the request and when it is needed"
#         unit: "days"
#     requirements:
#       - id: "mlt-orders"
#         condition: {match: "all", tests: [{fact: "sponsor-orders", is: true}]}
#         reason: "Only MLT can buy without sales tax,
#           by placing the order itself."
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests: [{fact: "days-ahead", compare: "at-least", to: {number: 45}}]
#         reason: "Ask MLT at least 45 days ahead, or as MLT’s Board says."
#     standard: "finances.fairgarden.org/policies/tax-exempt-purchases"
#     bindsFollowers: true
package handbook.mlt.policies["buying-without-sales-tax"]

import rego.v1

# METADATA
# title: "Buying without sales tax"
# description: >-
#   A purchase for the garden may be made without sales tax only
#   if all of these are true:
#
#   (a) MLT places the order itself;
#
#   (b) the time between the request and when it is needed is at least 45 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "sponsor-orders"
#     - "days-ahead"
#   standard: "finances.fairgarden.org/policies/tax-exempt-purchases"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/tax-exempt-purchases"
#       - "buying-without-sales-tax"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# sponsor-orders: whether MLT places the order itself; true or false
# days-ahead: the time between the request and when it is needed;
# a number of days
told_fact("sponsor-orders") := input.facts["sponsor-orders"] if is_boolean(input.facts["sponsor-orders"])

told_fact("days-ahead") := input.facts["days-ahead"] if is_number(input.facts["days-ahead"])

fact_pairs contains [id, value] if {
	some id in ["sponsor-orders", "days-ahead"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["sponsor-orders", "days-ahead"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT places the order itself
met contains "mlt-orders" if facts["sponsor-orders"] == true

# (b) the time between the request and when it is needed is at least 45 days
met contains "in-time" if facts["days-ahead"] >= 45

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
#     "mlt-orders": "Only MLT can buy without sales tax,
#       by placing the order itself."
#     "in-time": "Ask MLT at least 45 days ahead, or as MLT’s Board says."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
