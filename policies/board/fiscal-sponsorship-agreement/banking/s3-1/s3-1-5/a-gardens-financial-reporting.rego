# METADATA
# title: "A garden’s financial reporting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-gardens-financial-reporting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-gardens-financial-reporting"
#     title: "A garden’s financial reporting"
#     comments: "file://./comments.md#a-gardens-financial-reporting"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden with a sub-account"
#     verb: "is"
#     action: "up to date with its reporting"
#     facts:
#       - id: "quarterly-summaries-sent"
#         type: "yes-no"
#         label: "it sent MLT its quarterly financial summaries"
#         negative: "a quarterly summary is missing"
#       - id: "annual-budget-sent"
#         type: "yes-no"
#         label: "it gave MLT its annual budget"
#         negative: "it has given MLT no annual budget"
#       - id: "keeps-petty-cash"
#         type: "yes-no"
#         label: "it keeps petty cash"
#         negative: "it keeps no petty cash"
#       - id: "petty-cash-shared"
#         type: "yes-no"
#         label: "it shared its petty cash records at least quarterly"
#         negative: "it has not shared its petty cash records"
#     requirements:
#       - id: "quarterly"
#         condition:
#           match: "all"
#           tests: [{fact: "quarterly-summaries-sent", is: true}]
#         reason: "It sends quarterly summaries."
#       - id: "budget"
#         condition:
#           match: "all"
#           tests: [{fact: "annual-budget-sent", is: true}]
#         reason: "It provides an annual budget."
#       - id: "petty-cash"
#         condition:
#           match: "all"
#           tests: [{fact: "petty-cash-shared", is: true}]
#         unless: {match: "all", tests: [{fact: "keeps-petty-cash", is: false}]}
#         reason: "It shares its petty cash records at least quarterly."
#     bindsFollowers: true
package handbook.mlt.policies["a-gardens-financial-reporting"]

import rego.v1

# METADATA
# title: "A garden’s financial reporting"
# description: >-
#   A garden with a sub-account is up to date with its reporting only
#   if all of these are true:
#
#   (a) it sent MLT its quarterly financial summaries;
#
#   (b) it gave MLT its annual budget;
#
#   (c) it shared its petty cash records at least quarterly,
#   unless it keeps no petty cash.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "quarterly-summaries-sent"
#     - "annual-budget-sent"
#     - "keeps-petty-cash"
#     - "petty-cash-shared"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "a-gardens-financial-reporting"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# quarterly-summaries-sent: whether it sent MLT its quarterly financial
# summaries; true or false
# annual-budget-sent: whether it gave MLT its annual budget; true or false
# keeps-petty-cash: whether it keeps petty cash; true or false
# petty-cash-shared: whether it shared its petty cash records at least
# quarterly; true or false
told_fact("quarterly-summaries-sent") := input.facts["quarterly-summaries-sent"] if {
	is_boolean(input.facts["quarterly-summaries-sent"])
}

told_fact("annual-budget-sent") := input.facts["annual-budget-sent"] if is_boolean(input.facts["annual-budget-sent"])

told_fact("keeps-petty-cash") := input.facts["keeps-petty-cash"] if is_boolean(input.facts["keeps-petty-cash"])

told_fact("petty-cash-shared") := input.facts["petty-cash-shared"] if is_boolean(input.facts["petty-cash-shared"])

fact_pairs contains [id, value] if {
	some id in ["quarterly-summaries-sent", "annual-budget-sent", "keeps-petty-cash", "petty-cash-shared"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["quarterly-summaries-sent", "annual-budget-sent", "keeps-petty-cash", "petty-cash-shared"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it sent MLT its quarterly financial summaries
met contains "quarterly" if facts["quarterly-summaries-sent"] == true

# (b) it gave MLT its annual budget
met contains "budget" if facts["annual-budget-sent"] == true

# (c) it shared its petty cash records at least quarterly,
#     unless it keeps no petty cash
met contains "petty-cash" if facts["petty-cash-shared"] == true

# When (c) is not asked.
waived contains "petty-cash" if facts["keeps-petty-cash"] == false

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
#     quarterly: "It sends quarterly summaries."
#     budget: "It provides an annual budget."
#     "petty-cash": "It shares its petty cash records at least quarterly."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
