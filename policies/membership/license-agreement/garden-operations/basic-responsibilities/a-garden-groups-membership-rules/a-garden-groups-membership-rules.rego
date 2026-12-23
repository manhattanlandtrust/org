# METADATA
# title: "A garden group’s rules for joining"
# description: >-
#   MLT’s gardens are public land, not private clubs:
#   anyone may ask to join, and nobody is turned away for who they are.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-garden-groups-rules-for-joining"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-garden-groups-membership-rules"
#     title: "A garden group’s rules for joining"
#     comments: "file://./comments.md#a-garden-groups-rules-for-joining"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden group’s rules for joining"
#     verb: "are"
#     action: "acceptable"
#     facts:
#       - id: "restricted-by-residency"
#         type: "yes-no"
#         label: "the rules keep out people who live elsewhere"
#         negative: "the rules let anyone apply, wherever they live"
#       - id: "criteria-written"
#         type: "yes-no"
#         label: "the rules say what members are responsible for,
#           and how new members are accepted"
#         negative: "the rules do not say what members are responsible for,
#           or how new members are accepted"
#       - id: "discriminates"
#         type: "yes-no"
#         label: "the rules treat someone differently for who they are,
#           against New York’s human rights laws"
#         negative: "the rules treat nobody differently for who they are"
#     requirements:
#       - id: "open-to-all"
#         condition:
#           match: "all"
#           tests: [{fact: "restricted-by-residency", is: false}]
#         reason: "Anyone may apply to join a garden, wherever they live."
#       - id: "written"
#         condition:
#           match: "all"
#           tests: [{fact: "criteria-written", is: true}]
#         reason: "A garden group sets out in its rules what members are
#           responsible for, and how it accepts new members."
#       - id: "fair"
#         condition: {match: "all", tests: [{fact: "discriminates", is: false}]}
#         reason: "Nobody is turned away for who they are."
#     standard: "growth.fairgarden.org/policies/membership-rules"
#     bindsFollowers: true
package handbook.mlt.policies["a-garden-groups-membership-rules"]

import rego.v1

# METADATA
# title: "A garden group’s rules for joining"
# description: >-
#   A garden group’s rules for joining are acceptable only
#   if all of these are true:
#
#   (a) the rules let anyone apply, wherever they live;
#
#   (b) the rules say what members are responsible for,
#   and how new members are accepted;
#
#   (c) the rules treat nobody differently for who they are.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "restricted-by-residency"
#     - "criteria-written"
#     - "discriminates"
#   standard: "growth.fairgarden.org/policies/membership-rules"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "growth.fairgarden.org/policies/membership-rules"
#       - "a-garden-groups-membership-rules"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# restricted-by-residency: whether the rules keep out people who live elsewhere;
# true or false
# criteria-written: whether the rules say what members are responsible for,
# and how new members are accepted; true or false
# discriminates: whether the rules treat someone differently for who they are,
# against New York’s human rights laws; true or false
told_fact("restricted-by-residency") := input.facts["restricted-by-residency"] if {
	is_boolean(input.facts["restricted-by-residency"])
}

told_fact("criteria-written") := input.facts["criteria-written"] if is_boolean(input.facts["criteria-written"])

told_fact("discriminates") := input.facts.discriminates if is_boolean(input.facts.discriminates)

fact_pairs contains [id, value] if {
	some id in ["restricted-by-residency", "criteria-written", "discriminates"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["restricted-by-residency", "criteria-written", "discriminates"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the rules let anyone apply, wherever they live
met contains "open-to-all" if facts["restricted-by-residency"] == false

# (b) the rules say what members are responsible for,
#     and how new members are accepted
met contains "written" if facts["criteria-written"] == true

# (c) the rules treat nobody differently for who they are
met contains "fair" if facts.discriminates == false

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
#     "open-to-all": "Anyone may apply to join a garden, wherever they live."
#     written: "A garden group sets out in its rules what members are
#       responsible for, and how it accepts new members."
#     fair: "Nobody is turned away for who they are."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
