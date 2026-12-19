# METADATA
# title: "The minimum balance"
# description: >-
#   A sub-account below the bank’s minimum costs fees,
#   and what MLT puts in to restore it is not the garden’s to spend.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-minimum-balance"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-minimum-balance"
#     title: "The minimum balance"
#     comments: "file://./comments.md#the-minimum-balance"
#     kind: "permission"
#     topic: "money"
#     subject: "Money in a garden’s sub-account"
#     action: "be spent"
#     facts:
#       - id: "balance-after"
#         type: "money"
#         label: "the balance after spending it"
#       - id: "minimum-balance"
#         type: "money"
#         label: "the bank’s minimum balance"
#       - id: "restoring-funds"
#         type: "yes-no"
#         label: "it is money MLT put in to restore the minimum"
#         negative: "it is the garden’s own money"
#     requirements:
#       - id: "keeps-minimum"
#         condition:
#           match: "all"
#           tests:
#             - fact: "balance-after"
#               compare: "at-least"
#               to: {fact: "minimum-balance"}
#         reason: "The garden keeps at least the bank’s minimum balance in
#           its sub-account."
#       - id: "not-restoring-funds"
#         condition:
#           match: "all"
#           tests: [{fact: "restoring-funds", is: false}]
#         reason: "What MLT puts in to restore the minimum is never spent on the
#           garden’s activities."
#     standard: "finances.fairgarden.org/policies/minimum-balance"
#     bindsFollowers: true
package handbook.mlt.policies["the-minimum-balance"]

import rego.v1

# METADATA
# title: "The minimum balance"
# description: >-
#   Money in a garden’s sub-account may be spent only if all of these are true:
#
#   (a) the balance after spending it is at least the bank’s minimum balance;
#
#   (b) it is the garden’s own money.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "balance-after"
#     - "minimum-balance"
#     - "restoring-funds"
#   standard: "finances.fairgarden.org/policies/minimum-balance"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/minimum-balance"
#       - "the-minimum-balance"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# balance-after: the balance after spending it; an amount
# minimum-balance: the bank’s minimum balance; an amount
# restoring-funds: whether it is money MLT put in to restore the minimum;
# true or false
told_fact("balance-after") := input.facts["balance-after"] if is_number(input.facts["balance-after"])

told_fact("minimum-balance") := input.facts["minimum-balance"] if is_number(input.facts["minimum-balance"])

told_fact("restoring-funds") := input.facts["restoring-funds"] if is_boolean(input.facts["restoring-funds"])

fact_pairs contains [id, value] if {
	some id in ["balance-after", "minimum-balance", "restoring-funds"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["balance-after", "minimum-balance", "restoring-funds"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the balance after spending it is at least the bank’s minimum balance
met contains "keeps-minimum" if facts["balance-after"] >= facts["minimum-balance"]

# (b) it is the garden’s own money
met contains "not-restoring-funds" if facts["restoring-funds"] == false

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
#     "keeps-minimum": "The garden keeps at least the bank’s minimum balance in
#       its sub-account."
#     "not-restoring-funds": "What MLT puts in to restore the minimum is never
#       spent on the garden’s activities."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
