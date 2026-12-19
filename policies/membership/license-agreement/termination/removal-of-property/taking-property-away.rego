# METADATA
# title: "Taking property away"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-property-away"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-property-away"
#     title: "Taking property away"
#     comments: "file://./comments.md#taking-property-away"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Something of the garden group’s"
#     action: "be taken from the Garden when the Agreement ends"
#     facts:
#       - id: "personal-property"
#         type: "yes-no"
#         label: "it is the group’s own personal property"
#         negative: "it is not the group’s personal property"
#       - id: "planted-or-donated"
#         type: "yes-no"
#         label: "it is a plant, tree or shrub, or an improvement donated to
#           the Garden"
#         negative: "it is neither planted nor donated"
#     requirements:
#       - id: "personal"
#         condition:
#           match: "all"
#           tests: [{fact: "personal-property", is: true}]
#         reason: "The group removes its personal property."
#       - id: "stays"
#         condition:
#           match: "all"
#           tests: [{fact: "planted-or-donated", is: false}]
#         reason: "Plants and donated improvements stay in the Garden."
#     bindsFollowers: true
package handbook.mlt.policies["taking-property-away"]

import rego.v1

# METADATA
# title: "Taking property away"
# description: >-
#   Something of the garden group’s may be taken from the Garden
#   when the Agreement ends only if all of these are true:
#
#   (a) it is the group’s own personal property;
#
#   (b) it is neither planted nor donated.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "personal-property"
#     - "planted-or-donated"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "taking-property-away"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# personal-property: whether it is the group’s own personal property;
# true or false
# planted-or-donated: whether it is a plant, tree or shrub,
# or an improvement donated to the Garden; true or false
told_fact("personal-property") := input.facts["personal-property"] if is_boolean(input.facts["personal-property"])

told_fact("planted-or-donated") := input.facts["planted-or-donated"] if is_boolean(input.facts["planted-or-donated"])

fact_pairs contains [id, value] if {
	some id in ["personal-property", "planted-or-donated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["personal-property", "planted-or-donated"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is the group’s own personal property
met contains "personal" if facts["personal-property"] == true

# (b) it is neither planted nor donated
met contains "stays" if facts["planted-or-donated"] == false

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
#     personal: "The group removes its personal property."
#     stays: "Plants and donated improvements stay in the Garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
