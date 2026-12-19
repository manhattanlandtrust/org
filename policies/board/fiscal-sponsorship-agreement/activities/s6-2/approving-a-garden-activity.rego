# METADATA
# title: "Approving a garden activity that raises money"
# description: >-
#   MLT answers to the IRS for money raised under its name;
#   asking for donations is free, but charging, selling
#   and fundraisers are approved first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-garden-activity-that-raises-money"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-a-garden-activity"
#     title: "Approving a garden activity that raises money"
#     comments: "file://./comments.md#approving-a-garden-activity-that-raises-money"
#     kind: "choice"
#     topic: "events"
#     lead: "A garden activity needs"
#     facts:
#       - id: "formal-fundraiser"
#         type: "yes-no"
#         label: "it is a formal fundraiser, such as an event with tickets
#           or an auction"
#         negative: "it is not a formal fundraiser"
#       - id: "charges-or-sells"
#         type: "yes-no"
#         label: "it charges an entry fee, sells goods or services,
#           or otherwise asks for payments that are not voluntary"
#         negative: "it only accepts optional donations, if anything"
#     outcomes:
#       - {id: "written", label: "MLT’s approval in writing"}
#       - {id: "prior", label: "MLT’s approval before it happens"}
#       - {id: "none", label: "no approval from MLT"}
#     cases:
#       - id: "fundraiser"
#         condition:
#           match: "all"
#           tests: [{fact: "formal-fundraiser", is: true}]
#         outcome: "written"
#       - id: "revenue"
#         condition:
#           match: "all"
#           tests: [{fact: "charges-or-sells", is: true}]
#         outcome: "prior"
#     otherwise: "none"
#     standard: "events.fairgarden.org/policies/activity-approval"
#     bindsFollowers: true
package handbook.mlt.policies["approving-a-garden-activity"]

import rego.v1

# METADATA
# title: "Approving a garden activity that raises money"
# description: >-
#   A garden activity needs the first of these that applies:
#
#   (a) MLT’s approval in writing, if it is a formal fundraiser,
#   such as an event with tickets or an auction;
#
#   (b) MLT’s approval before it happens, if it charges an entry fee,
#   sells goods or services, or otherwise asks for payments
#   that are not voluntary;
#
#   (c) no approval from MLT, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "events"
#   facts:
#     - "formal-fundraiser"
#     - "charges-or-sells"
#   standard: "events.fairgarden.org/policies/activity-approval"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "events.fairgarden.org/policies/activity-approval"
#       - "approving-a-garden-activity"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# formal-fundraiser: whether it is a formal fundraiser,
# such as an event with tickets or an auction; true or false
# charges-or-sells: whether it charges an entry fee, sells goods or services,
# or otherwise asks for payments that are not voluntary; true or false
told_fact("formal-fundraiser") := input.facts["formal-fundraiser"] if is_boolean(input.facts["formal-fundraiser"])

told_fact("charges-or-sells") := input.facts["charges-or-sells"] if is_boolean(input.facts["charges-or-sells"])

fact_pairs contains [id, value] if {
	some id in ["formal-fundraiser", "charges-or-sells"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["formal-fundraiser", "charges-or-sells"]; not id in told]

# (a) MLT’s approval in writing, if it is a formal fundraiser,
#     such as an event with tickets or an auction
fits contains "fundraiser" if facts["formal-fundraiser"] == true

# (b) MLT’s approval before it happens, if it charges an entry fee,
#     sells goods or services, or otherwise asks for payments
#     that are not voluntary
fits contains "revenue" if facts["charges-or-sells"] == true

default first_fit := "none"

# The first case that fits is the answer, and otherwise the last.
first_fit := "written" if {
	"fundraiser" in fits
} else := "prior" if {
	"revenue" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"written": "MLT’s approval in writing",
	"prior": "MLT’s approval before it happens",
	"none": "no approval from MLT",
}
