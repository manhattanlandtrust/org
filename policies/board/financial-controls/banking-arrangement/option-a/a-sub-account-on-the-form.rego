# METADATA
# title: "A sub-account on the form"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-sub-account-on-the-form"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-sub-account-on-the-form"
#     title: "A sub-account on the form"
#     comments: "file://./comments.md#a-sub-account-on-the-form"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s Option A on the form"
#     verb: "is"
#     action: "filled in"
#     facts:
#       - id: "four-signers"
#         type: "yes-no"
#         label: "it names four signers, two from MLT and two from the garden"
#         negative: "it names fewer"
#       - id: "cards-said"
#         type: "yes-no"
#         label: "it says whether debit cards are authorized,
#           and who holds them"
#         negative: "it says nothing of debit cards"
#       - id: "minimum-said"
#         type: "yes-no"
#         label: "it gives the minimum balance, and who provides it"
#         negative: "the minimum balance is left blank"
#     requirements:
#       - id: "four-signers"
#         condition: {match: "all", tests: [{fact: "four-signers", is: true}]}
#         reason: "Four signers: two from MLT, two from the garden."
#       - id: "cards-said"
#         condition: {match: "all", tests: [{fact: "cards-said", is: true}]}
#         reason: "Say whether debit cards are authorized."
#       - id: "minimum-said"
#         condition: {match: "all", tests: [{fact: "minimum-said", is: true}]}
#         reason: "Give the minimum balance."
#     bindsFollowers: true
package handbook.mlt.policies["a-sub-account-on-the-form"]

import rego.v1

# METADATA
# title: "A sub-account on the form"
# description: >-
#   A garden’s Option A on the form is filled in only if all of these are true:
#
#   (a) it names four signers, two from MLT and two from the garden;
#
#   (b) it says whether debit cards are authorized, and who holds them;
#
#   (c) it gives the minimum balance, and who provides it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "four-signers"
#     - "cards-said"
#     - "minimum-said"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# four-signers: whether it names four signers, two from MLT
# and two from the garden; true or false
# cards-said: whether it says whether debit cards are authorized,
# and who holds them; true or false
# minimum-said: whether it gives the minimum balance, and who provides it;
# true or false
told_fact("four-signers") := input.facts["four-signers"] if is_boolean(input.facts["four-signers"])

told_fact("cards-said") := input.facts["cards-said"] if is_boolean(input.facts["cards-said"])

told_fact("minimum-said") := input.facts["minimum-said"] if is_boolean(input.facts["minimum-said"])

fact_pairs contains [id, value] if {
	some id in ["four-signers", "cards-said", "minimum-said"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["four-signers", "cards-said", "minimum-said"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it names four signers, two from MLT and two from the garden
met contains "four-signers" if facts["four-signers"] == true

# (b) it says whether debit cards are authorized, and who holds them
met contains "cards-said" if facts["cards-said"] == true

# (c) it gives the minimum balance, and who provides it
met contains "minimum-said" if facts["minimum-said"] == true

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
#     "four-signers": "Four signers: two from MLT, two from the garden."
#     "cards-said": "Say whether debit cards are authorized."
#     "minimum-said": "Give the minimum balance."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
