# METADATA
# title: "Securing donations after an event"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#securing-donations-after-an-event"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "securing-event-donations"
#     title: "Securing donations after an event"
#     comments: "file://./comments.md#securing-donations-after-an-event"
#     kind: "permission"
#     topic: "money"
#     subject: "What a portable box collected"
#     verb: "is"
#     action: "secured and deposited"
#     facts:
#       - id: "secured"
#         type: "yes-no"
#         label: "it was secured promptly after the event"
#         negative: "it was not secured after the event"
#       - id: "days-since-collected"
#         type: "number"
#         label: "the time between the event and depositing it in the designated
#           MLT account"
#         unit: "days"
#     requirements:
#       - id: "secured"
#         condition: {match: "all", tests: [{fact: "secured", is: true}]}
#         reason: "It is secured promptly."
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-since-collected"
#               compare: "at-most"
#               to: {number: 45}
#         reason: "It is deposited within the agreed timeframe."
#     bindsFollowers: true
package handbook.mlt.policies["securing-event-donations"]

import rego.v1

# METADATA
# title: "Securing donations after an event"
# description: >-
#   What a portable box collected is secured and deposited only
#   if all of these are true:
#
#   (a) it was secured promptly after the event;
#
#   (b) the time between the event and depositing it in the designated MLT
#   account is at most 45 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "secured"
#     - "days-since-collected"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "securing-event-donations"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# secured: whether it was secured promptly after the event; true or false
# days-since-collected: the time between the event
# and depositing it in the designated MLT account; a number of days
told_fact("secured") := input.facts.secured if is_boolean(input.facts.secured)

told_fact("days-since-collected") := input.facts["days-since-collected"] if {
	is_number(input.facts["days-since-collected"])
}

fact_pairs contains [id, value] if {
	some id in ["secured", "days-since-collected"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["secured", "days-since-collected"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was secured promptly after the event
met contains "secured" if facts.secured == true

# (b) the time between the event and depositing it in the designated MLT account
#     is at most 45 days
met contains "in-time" if facts["days-since-collected"] <= 45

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
#     secured: "It is secured promptly."
#     "in-time": "It is deposited within the agreed timeframe."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
