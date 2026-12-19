# METADATA
# title: "A licensed garden as a Member Garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-licensed-garden-as-a-member-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-licensed-garden-as-member"
#     title: "A licensed garden as a Member Garden"
#     comments: "file://./comments.md#a-licensed-garden-as-a-member-garden"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden"
#     verb: "is"
#     action: "a Member Garden"
#     facts:
#       - id: "license-in-effect"
#         type: "yes-no"
#         label: "its License Agreement is in effect"
#         negative: "it has no License Agreement in effect"
#     requirements:
#       - id: "licensed"
#         condition:
#           match: "all"
#           tests: [{fact: "license-in-effect", is: true}]
#         reason: "Membership comes with the Agreement."
#     bindsFollowers: true
package handbook.mlt.policies["a-licensed-garden-as-member"]

import rego.v1

# METADATA
# title: "A licensed garden as a Member Garden"
# description: >-
#   A garden is a Member Garden only if its License Agreement is in effect.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "license-in-effect"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "a-licensed-garden-as-member"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# license-in-effect: whether its License Agreement is in effect; true or false
told_fact("license-in-effect") := input.facts["license-in-effect"] if is_boolean(input.facts["license-in-effect"])

fact_pairs contains ["license-in-effect", value] if value := told_fact("license-in-effect")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["license-in-effect"] if not "license-in-effect" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) its License Agreement is in effect
met contains "licensed" if facts["license-in-effect"] == true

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
#   reason_words: {licensed: "Membership comes with the Agreement."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
