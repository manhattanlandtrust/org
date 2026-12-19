# METADATA
# title: "The quarterly report"
# description: >-
#   MLT sees what every sponsored garden took in and spent, with the receipts,
#   four times a year.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-quarterly-report"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-quarterly-report"
#     title: "The quarterly report"
#     comments: "file://./comments.md#the-quarterly-report"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s quarterly report"
#     verb: "is"
#     action: "complete and on time"
#     facts:
#       - id: "main-account"
#         type: "yes-no"
#         label: "MLT holds the garden’s money in its main account (Option B)"
#         negative: "the garden has its own sub-account (Option A)"
#       - id: "sent-by-due-date"
#         type: "yes-no"
#         label: "it was sent by its quarter’s due date:
#           August 30, November 30, February 28 or May 30"
#         negative: "it was sent after its quarter’s due date"
#       - id: "receipts-attached"
#         type: "yes-no"
#         label: "every check and receipt is attached"
#         negative: "some checks or receipts are missing"
#       - id: "petty-cash-reported"
#         type: "yes-no"
#         label: "petty cash is reported from its opening to its
#           closing balance"
#         negative: "petty cash is not reported"
#       - id: "keeps-petty-cash"
#         type: "yes-no"
#         label: "the garden keeps petty cash"
#         negative: "the garden keeps no petty cash"
#     requirements:
#       - id: "due-date"
#         condition:
#           match: "all"
#           tests: [{fact: "sent-by-due-date", is: true}]
#         unless: {match: "all", tests: [{fact: "main-account", is: true}]}
#         reason: "The report goes to MLT by its quarter’s due date."
#       - id: "receipts"
#         condition:
#           match: "all"
#           tests: [{fact: "receipts-attached", is: true}]
#         unless: {match: "all", tests: [{fact: "main-account", is: true}]}
#         reason: "Every check and receipt is attached."
#       - id: "petty-cash"
#         condition:
#           match: "all"
#           tests: [{fact: "petty-cash-reported", is: true}]
#         unless: {match: "all", tests: [{fact: "keeps-petty-cash", is: false}]}
#         reason: "Petty cash is reported, from its opening balance to its
#           closing one, at least each quarter."
#     standard: "finances.fairgarden.org/policies/reports"
#     bindsFollowers: true
package handbook.mlt.policies["garden-quarterly-report"]

import rego.v1

# METADATA
# title: "The quarterly report"
# description: >-
#   A garden’s quarterly report is complete and on time only
#   if all of these are true:
#
#   (a) it was sent by its quarter’s due date: August 30, November 30,
#   February 28 or May 30, unless MLT holds the garden’s money in its main
#   account (Option B);
#
#   (b) every check and receipt is attached, unless MLT holds the garden’s money
#   in its main account (Option B);
#
#   (c) petty cash is reported from its opening to its closing balance,
#   unless the garden keeps no petty cash.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "main-account"
#     - "sent-by-due-date"
#     - "receipts-attached"
#     - "petty-cash-reported"
#     - "keeps-petty-cash"
#   standard: "finances.fairgarden.org/policies/reports"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# main-account: whether MLT holds the garden’s money in its main account (Option
# B); true or false
# sent-by-due-date: whether it was sent by its quarter’s due date:
# August 30, November 30, February 28 or May 30; true or false
# receipts-attached: whether every check and receipt is attached; true or false
# petty-cash-reported: whether petty cash is reported from its opening to its
# closing balance; true or false
# keeps-petty-cash: whether the garden keeps petty cash; true or false
told_fact("main-account") := input.facts["main-account"] if is_boolean(input.facts["main-account"])

told_fact("sent-by-due-date") := input.facts["sent-by-due-date"] if is_boolean(input.facts["sent-by-due-date"])

told_fact("receipts-attached") := input.facts["receipts-attached"] if is_boolean(input.facts["receipts-attached"])

told_fact("petty-cash-reported") := input.facts["petty-cash-reported"] if is_boolean(input.facts["petty-cash-reported"])

told_fact("keeps-petty-cash") := input.facts["keeps-petty-cash"] if is_boolean(input.facts["keeps-petty-cash"])

fact_pairs contains [id, value] if {
	some id in ["main-account", "sent-by-due-date", "receipts-attached", "petty-cash-reported", "keeps-petty-cash"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["main-account", "sent-by-due-date", "receipts-attached", "petty-cash-reported", "keeps-petty-cash"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was sent by its quarter’s due date: August 30, November 30,
#     February 28 or May 30, unless MLT holds the garden’s money in its main
#     account (Option B)
met contains "due-date" if facts["sent-by-due-date"] == true

# (b) every check and receipt is attached, unless MLT holds the garden’s money
#     in its main account (Option B)
met contains "receipts" if facts["receipts-attached"] == true

# (c) petty cash is reported from its opening to its closing balance,
#     unless the garden keeps no petty cash
met contains "petty-cash" if facts["petty-cash-reported"] == true

# When (a) is not asked.
waived contains "due-date" if facts["main-account"] == true

# When (b) is not asked.
waived contains "receipts" if facts["main-account"] == true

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
#     "due-date": "The report goes to MLT by its quarter’s due date."
#     receipts: "Every check and receipt is attached."
#     "petty-cash": "Petty cash is reported, from its opening balance to its
#       closing one, at least each quarter."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
