# METADATA
# title: "Political campaigning"
# description: >-
#   MLT is a public charity: it, its gardens and their groups may never take
#   sides in an election, or it loses its tax exemption.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#political-campaigning"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "political-campaigning"
#     title: "Political campaigning"
#     comments: "file://./comments.md#political-campaigning"
#     kind: "permission"
#     topic: "communications"
#     subject: "A garden group or its gardeners"
#     action: "take part in a political campaign"
#     facts:
#       - id: "for-or-against-a-candidate"
#         type: "yes-no"
#         label: "it supports or opposes a candidate for public office,
#           or their party"
#         negative: "it does not support or oppose a candidate"
#       - id: "in-own-name"
#         type: "yes-no"
#         label: "a gardener does it in their own name only,
#           with nothing said or implied about MLT or the garden"
#         negative: "it is done as, or seen as, the garden or MLT"
#     requirements:
#       - id: "no-candidates"
#         condition:
#           match: "all"
#           tests: [{fact: "for-or-against-a-candidate", is: false}]
#         unless: {match: "all", tests: [{fact: "in-own-name", is: true}]}
#         reason: "No garden group, and no gardener as one,
#           supports or opposes a candidate: no rallies, signs, literature,
#           money or garden property for one."
#     standard: "www.fairgarden.org/policies/political-activity"
#     bindsFollowers: true
package handbook.mlt.policies["political-campaigning"]

import rego.v1

# METADATA
# title: "Political campaigning"
# description: >-
#   A garden group or its gardeners may take part in a political campaign only
#   if it does not support or oppose a candidate,
#   unless a gardener does it in their own name only,
#   with nothing said or implied about MLT or the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "for-or-against-a-candidate"
#     - "in-own-name"
#   standard: "www.fairgarden.org/policies/political-activity"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "www.fairgarden.org/policies/political-activity"
#       - "political-campaigning"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-or-against-a-candidate: whether it supports
# or opposes a candidate for public office, or their party; true or false
# in-own-name: whether a gardener does it in their own name only,
# with nothing said or implied about MLT or the garden; true or false
told_fact("for-or-against-a-candidate") := input.facts["for-or-against-a-candidate"] if {
	is_boolean(input.facts["for-or-against-a-candidate"])
}

told_fact("in-own-name") := input.facts["in-own-name"] if is_boolean(input.facts["in-own-name"])

fact_pairs contains [id, value] if {
	some id in ["for-or-against-a-candidate", "in-own-name"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["for-or-against-a-candidate", "in-own-name"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it does not support or oppose a candidate, unless a gardener does it in
#     their own name only, with nothing said or implied about MLT or the garden
met contains "no-candidates" if facts["for-or-against-a-candidate"] == false

# When (a) is not asked.
waived contains "no-candidates" if facts["in-own-name"] == true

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
#     "no-candidates": "No garden group, and no gardener as one,
#       supports or opposes a candidate: no rallies, signs, literature,
#       money or garden property for one."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
