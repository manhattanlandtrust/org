# METADATA
# title: "Becoming a Member Garden"
# description: >-
#   MLT’s members are the gardens and open spaces it owns,
#   each run by its neighbors.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#becoming-a-member-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-member-garden"
#     title: "Becoming a Member Garden"
#     comments: "file://./comments.md#becoming-a-member-garden"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden or open space"
#     action: "become a Member Garden"
#     facts:
#       - id: "is-organization"
#         type: "yes-no"
#         label: "it is a community garden, park,
#           playground or other open space run by a volunteer neighborhood group
#           or another nonprofit"
#         negative: "nobody runs it as a group"
#       - id: "runs-a-space"
#         type: "yes-no"
#         label: "MLT owns its land"
#         negative: "MLT does not own its land"
#       - id: "agreement-signed"
#         type: "yes-no"
#         label: "its group has signed the Garden License Agreement"
#         negative: "its group has not signed the Garden License Agreement"
#     requirements:
#       - id: "a-group"
#         condition:
#           match: "all"
#           tests: [{fact: "is-organization", is: true}]
#         reason: "A Member Garden is run by a volunteer neighborhood group
#           or another nonprofit."
#       - id: "mlt-land"
#         condition: {match: "all", tests: [{fact: "runs-a-space", is: true}]}
#         reason: "Membership is open to the gardens and open spaces MLT owns."
#       - id: "licensed"
#         condition:
#           match: "all"
#           tests: [{fact: "agreement-signed", is: true}]
#         reason: "A garden is a Member Garden once its group signs the Garden
#           License Agreement."
#     standard: "membership.fairgarden.org/policies/joining"
#     covers: "who-belongs"
package handbook.mlt.policies["becoming-a-member-garden"]

import rego.v1

# METADATA
# title: "Becoming a Member Garden"
# description: >-
#   A garden or open space may become a Member Garden only
#   if all of these are true:
#
#   (a) it is a community garden, park, playground
#   or other open space run by a volunteer neighborhood group
#   or another nonprofit;
#
#   (b) MLT owns its land;
#
#   (c) its group has signed the Garden License Agreement.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "is-organization"
#     - "runs-a-space"
#     - "agreement-signed"
#   standard: "membership.fairgarden.org/policies/joining"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-organization: whether it is a community garden, park,
# playground or other open space run by a volunteer neighborhood group
# or another nonprofit; true or false
# runs-a-space: whether MLT owns its land; true or false
# agreement-signed: whether its group has signed the Garden License Agreement;
# true or false
told_fact("is-organization") := input.facts["is-organization"] if is_boolean(input.facts["is-organization"])

told_fact("runs-a-space") := input.facts["runs-a-space"] if is_boolean(input.facts["runs-a-space"])

told_fact("agreement-signed") := input.facts["agreement-signed"] if is_boolean(input.facts["agreement-signed"])

fact_pairs contains [id, value] if {
	some id in ["is-organization", "runs-a-space", "agreement-signed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["is-organization", "runs-a-space", "agreement-signed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a community garden, park, playground or other open space run by a
#     volunteer neighborhood group or another nonprofit
met contains "a-group" if facts["is-organization"] == true

# (b) MLT owns its land
met contains "mlt-land" if facts["runs-a-space"] == true

# (c) its group has signed the Garden License Agreement
met contains "licensed" if facts["agreement-signed"] == true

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
#     "a-group": "A Member Garden is run by a volunteer neighborhood group
#       or another nonprofit."
#     "mlt-land": "Membership is open to the gardens and open spaces MLT owns."
#     licensed: "A garden is a Member Garden once its group signs the Garden
#       License Agreement."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
