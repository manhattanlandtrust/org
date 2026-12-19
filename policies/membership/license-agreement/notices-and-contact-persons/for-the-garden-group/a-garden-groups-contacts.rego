# METADATA
# title: "A garden group’s contacts"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-garden-groups-contacts"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-garden-groups-contacts"
#     title: "A garden group’s contacts"
#     comments: "file://./comments.md#a-garden-groups-contacts"
#     kind: "permission"
#     topic: "communications"
#     subject: "A garden group’s contact persons"
#     verb: "are"
#     action: "enough"
#     facts:
#       - id: "contacts"
#         type: "number"
#         label: "the number of contact persons it gave"
#     requirements:
#       - id: "two"
#         condition:
#           match: "all"
#           tests: [{fact: "contacts", compare: "at-least", to: {number: 2}}]
#         reason: "It gives at least two contact persons."
#     bindsFollowers: true
package handbook.mlt.policies["a-garden-groups-contacts"]

import rego.v1

# METADATA
# title: "A garden group’s contacts"
# description: >-
#   A garden group’s contact persons are enough only
#   if the number of contact persons it gave is at least 2.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "contacts"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "a-garden-groups-contacts"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# contacts: the number of contact persons it gave; a number
told_fact("contacts") := input.facts.contacts if is_number(input.facts.contacts)

fact_pairs contains ["contacts", value] if value := told_fact("contacts")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["contacts"] if not "contacts" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of contact persons it gave is at least 2
met contains "two" if facts.contacts >= 2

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
#   reason_words: {two: "It gives at least two contact persons."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
