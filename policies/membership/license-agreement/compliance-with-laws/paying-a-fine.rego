# METADATA
# title: "Paying a fine"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#paying-a-fine"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "paying-a-fine"
#     title: "Paying a fine"
#     comments: "file://./comments.md#paying-a-fine"
#     kind: "permission"
#     topic: "money"
#     subject: "The Board"
#     action: "require the garden group to pay a fine or penalty"
#     facts:
#       - id: "violation-by-the-group"
#         type: "yes-no"
#         label: "it was incurred by the group’s violation of a law
#           or ordinance"
#         negative: "the group did not cause it"
#     requirements:
#       - id: "caused"
#         condition:
#           match: "all"
#           tests: [{fact: "violation-by-the-group", is: true}]
#         reason: "Only fines the group’s own violation incurred."
#     bindsFollowers: true
package handbook.mlt.policies["paying-a-fine"]

import rego.v1

# METADATA
# title: "Paying a fine"
# description: >-
#   The Board may require the garden group to pay a fine or penalty only
#   if it was incurred by the group’s violation of a law or ordinance.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "violation-by-the-group"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement": ["paying-a-fine"]
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# violation-by-the-group: whether it was incurred by the group’s violation of a
# law or ordinance; true or false
told_fact("violation-by-the-group") := input.facts["violation-by-the-group"] if {
	is_boolean(input.facts["violation-by-the-group"])
}

fact_pairs contains ["violation-by-the-group", value] if value := told_fact("violation-by-the-group")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["violation-by-the-group"] if not "violation-by-the-group" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was incurred by the group’s violation of a law or ordinance
met contains "caused" if facts["violation-by-the-group"] == true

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
#   reason_words: {caused: "Only fines the group’s own violation incurred."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"paying-a-fine": {
		"says": "Require the garden group to pay a fine or penalty",
		"outcome": "board",
		"label": "the Board",
		"authority": "board",
	},
}
