# METADATA
# title: "Using a debit card"
# description: >-
#   A card is quick, and cash taken out of the account is hard to account for.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-a-debit-card"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-a-debit-card"
#     title: "Using a debit card"
#     comments: "file://./comments.md#using-a-debit-card"
#     kind: "permission"
#     topic: "money"
#     subject: "A debit card on a garden’s sub-account"
#     action: "be used"
#     facts:
#       - id: "cards-approved"
#         type: "yes-no"
#         label: "MLT approved debit cards for the garden, two at most"
#         negative: "MLT has not approved debit cards for the garden"
#       - id: "held-by-cosigner"
#         type: "yes-no"
#         label: "the card is held by one of the account’s co-signers"
#         negative: "the card is not held by a co-signer"
#       - id: "cash"
#         type: "yes-no"
#         label: "it takes out cash, at an ATM or as cash back"
#         negative: "it takes out no cash"
#       - id: "suspended"
#         type: "yes-no"
#         label: "MLT has suspended or deactivated the card"
#         negative: "MLT has not suspended the card"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "cards-approved", is: true}]}
#         reason: "Only with MLT’s approval, and two cards at most."
#       - id: "cosigner"
#         condition:
#           match: "all"
#           tests: [{fact: "held-by-cosigner", is: true}]
#         reason: "Cards are held by the account’s co-signers."
#       - id: "no-cash"
#         condition: {match: "all", tests: [{fact: "cash", is: false}]}
#         reason: "A debit card is never used at an ATM or for cash back."
#       - id: "active"
#         condition: {match: "all", tests: [{fact: "suspended", is: false}]}
#         reason: "MLT may suspend a card when it suspects misuse
#           or procedures are not followed."
#     standard: "finances.fairgarden.org/policies/debit-cards"
#     bindsFollowers: true
package handbook.mlt.policies["using-a-debit-card"]

import rego.v1

# METADATA
# title: "Using a debit card"
# description: >-
#   A debit card on a garden’s sub-account may be used only
#   if all of these are true:
#
#   (a) MLT approved debit cards for the garden, two at most;
#
#   (b) the card is held by one of the account’s co-signers;
#
#   (c) it takes out no cash;
#
#   (d) MLT has not suspended the card.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "cards-approved"
#     - "held-by-cosigner"
#     - "cash"
#     - "suspended"
#   standard: "finances.fairgarden.org/policies/debit-cards"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/debit-cards"
#       - "using-a-debit-card"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# cards-approved: whether MLT approved debit cards for the garden, two at most;
# true or false
# held-by-cosigner: whether the card is held by one of the account’s co-signers;
# true or false
# cash: whether it takes out cash, at an ATM or as cash back; true or false
# suspended: whether MLT has suspended or deactivated the card; true or false
told_fact("cards-approved") := input.facts["cards-approved"] if is_boolean(input.facts["cards-approved"])

told_fact("held-by-cosigner") := input.facts["held-by-cosigner"] if is_boolean(input.facts["held-by-cosigner"])

told_fact("cash") := input.facts.cash if is_boolean(input.facts.cash)

told_fact("suspended") := input.facts.suspended if is_boolean(input.facts.suspended)

fact_pairs contains [id, value] if {
	some id in ["cards-approved", "held-by-cosigner", "cash", "suspended"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["cards-approved", "held-by-cosigner", "cash", "suspended"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT approved debit cards for the garden, two at most
met contains "approved" if facts["cards-approved"] == true

# (b) the card is held by one of the account’s co-signers
met contains "cosigner" if facts["held-by-cosigner"] == true

# (c) it takes out no cash
met contains "no-cash" if facts.cash == false

# (d) MLT has not suspended the card
met contains "active" if facts.suspended == false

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
#     approved: "Only with MLT’s approval, and two cards at most."
#     cosigner: "Cards are held by the account’s co-signers."
#     "no-cash": "A debit card is never used at an ATM or for cash back."
#     active: "MLT may suspend a card when it suspects misuse
#       or procedures are not followed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
