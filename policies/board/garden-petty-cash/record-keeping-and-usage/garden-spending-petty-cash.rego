# METADATA
# title: "Spending petty cash"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#spending-petty-cash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-spending-petty-cash"
#     title: "Spending petty cash"
#     comments: "file://./comments.md#spending-petty-cash"
#     kind: "permission"
#     topic: "money"
#     subject: "Petty cash"
#     action: "be spent on something"
#     facts:
#       - id: "small-and-immediate"
#         type: "yes-no"
#         label: "it is a small, immediate need of the garden’s,
#           such as emergency supplies, a little hardware or postage"
#         negative: "it is not a small, immediate need of the garden’s"
#       - id: "petty-cost"
#         type: "money"
#         label: "what it costs"
#       - id: "petty-limit"
#         type: "money"
#         label: "the most the garden allows from petty cash at once"
#       - id: "logged"
#         type: "yes-no"
#         label: "it goes in the ledger, with its date, amount and purpose"
#         negative: "it does not go in the ledger"
#     requirements:
#       - id: "small-need"
#         condition:
#           match: "all"
#           tests: [{fact: "small-and-immediate", is: true}]
#         reason: "Petty cash is only for small,
#           immediate needs that serve the garden’s mission.
#           The custodian answers to MLT for anything else."
#       - id: "within-limit"
#         condition:
#           match: "all"
#           tests:
#             - fact: "petty-cost"
#               compare: "at-most"
#               to: {fact: "petty-limit"}
#         reason: "It is more than the garden allows from petty cash at once."
#       - id: "logged"
#         condition: {match: "all", tests: [{fact: "logged", is: true}]}
#         reason: "Every transaction goes in the ledger."
#     standard: "finances.fairgarden.org/policies/petty-cash-spending"
#     bindsFollowers: true
package handbook.mlt.policies["garden-spending-petty-cash"]

import rego.v1

# METADATA
# title: "Spending petty cash"
# description: >-
#   Petty cash may be spent on something only if all of these are true:
#
#   (a) it is a small, immediate need of the garden’s,
#   such as emergency supplies, a little hardware or postage;
#
#   (b) what it costs is at most the most the garden allows from petty cash
#   at once;
#
#   (c) it goes in the ledger, with its date, amount and purpose.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "small-and-immediate"
#     - "petty-cost"
#     - "petty-limit"
#     - "logged"
#   standard: "finances.fairgarden.org/policies/petty-cash-spending"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# small-and-immediate: whether it is a small, immediate need of the garden’s,
# such as emergency supplies, a little hardware or postage; true or false
# petty-cost: what it costs; an amount
# petty-limit: the most the garden allows from petty cash at once; an amount
# logged: whether it goes in the ledger, with its date, amount and purpose;
# true or false
told_fact("small-and-immediate") := input.facts["small-and-immediate"] if is_boolean(input.facts["small-and-immediate"])

told_fact("petty-cost") := input.facts["petty-cost"] if is_number(input.facts["petty-cost"])

told_fact("petty-limit") := input.facts["petty-limit"] if is_number(input.facts["petty-limit"])

told_fact("logged") := input.facts.logged if is_boolean(input.facts.logged)

fact_pairs contains [id, value] if {
	some id in ["small-and-immediate", "petty-cost", "petty-limit", "logged"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["small-and-immediate", "petty-cost", "petty-limit", "logged"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a small, immediate need of the garden’s, such as emergency supplies,
#     a little hardware or postage
met contains "small-need" if facts["small-and-immediate"] == true

# (b) what it costs is at most the most the garden allows from petty cash
#     at once
met contains "within-limit" if facts["petty-cost"] <= facts["petty-limit"]

# (c) it goes in the ledger, with its date, amount and purpose
met contains "logged" if facts.logged == true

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
#     "small-need": "Petty cash is only for small,
#       immediate needs that serve the garden’s mission.
#       The custodian answers to MLT for anything else."
#     "within-limit": "It is more than the garden allows from petty cash
#       at once."
#     logged: "Every transaction goes in the ledger."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
