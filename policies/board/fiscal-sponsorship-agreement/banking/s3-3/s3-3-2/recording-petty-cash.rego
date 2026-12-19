# METADATA
# title: "Recording petty cash"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#recording-petty-cash"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "recording-petty-cash"
#     title: "Recording petty cash"
#     comments: "file://./comments.md#recording-petty-cash"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s petty cash"
#     verb: "is"
#     action: "recorded as it should be"
#     facts:
#       - id: "logged"
#         type: "yes-no"
#         label: "every transaction is logged"
#         negative: "some transactions are not logged"
#       - id: "under-option-a"
#         type: "yes-no"
#         label: "the garden has a sub-account"
#         negative: "the garden’s money is in MLT’s main account"
#       - id: "in-quarterly-summary"
#         type: "yes-no"
#         label: "its transactions are in the quarterly summaries"
#         negative: "its transactions are left out of the quarterly summaries"
#     requirements:
#       - id: "logged"
#         condition: {match: "all", tests: [{fact: "logged", is: true}]}
#         reason: "Petty cash transactions are logged."
#       - id: "reported"
#         condition:
#           match: "all"
#           tests: [{fact: "in-quarterly-summary", is: true}]
#         unless: {match: "all", tests: [{fact: "under-option-a", is: false}]}
#         reason: "Under Option A they are reported in the quarterly summaries."
#     bindsFollowers: true
package handbook.mlt.policies["recording-petty-cash"]

import rego.v1

# METADATA
# title: "Recording petty cash"
# description: >-
#   A garden’s petty cash is recorded as it should be only
#   if all of these are true:
#
#   (a) every transaction is logged;
#
#   (b) its transactions are in the quarterly summaries,
#   unless the garden’s money is in MLT’s main account.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "logged"
#     - "under-option-a"
#     - "in-quarterly-summary"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "recording-petty-cash"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# logged: whether every transaction is logged; true or false
# under-option-a: whether the garden has a sub-account; true or false
# in-quarterly-summary: whether its transactions are in the quarterly summaries;
# true or false
told_fact("logged") := input.facts.logged if is_boolean(input.facts.logged)

told_fact("under-option-a") := input.facts["under-option-a"] if is_boolean(input.facts["under-option-a"])

told_fact("in-quarterly-summary") := input.facts["in-quarterly-summary"] if {
	is_boolean(input.facts["in-quarterly-summary"])
}

fact_pairs contains [id, value] if {
	some id in ["logged", "under-option-a", "in-quarterly-summary"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["logged", "under-option-a", "in-quarterly-summary"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) every transaction is logged
met contains "logged" if facts.logged == true

# (b) its transactions are in the quarterly summaries,
#     unless the garden’s money is in MLT’s main account
met contains "reported" if facts["in-quarterly-summary"] == true

# When (b) is not asked.
waived contains "reported" if facts["under-option-a"] == false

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
#   reason_words:
#     logged: "Petty cash transactions are logged."
#     reported: "Under Option A they are reported in the quarterly summaries."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
