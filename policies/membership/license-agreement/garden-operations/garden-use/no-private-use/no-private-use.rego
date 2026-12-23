# METADATA
# title: "No private use"
# description: >-
#   A community garden is for the public, not for anyone’s own gain
#   or convenience.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-private-use"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-private-use"
#     title: "No private use"
#     comments: "file://./comments.md#no-private-use"
#     kind: "permission"
#     topic: "spaces"
#     subject: "An activity"
#     action: "take place in a garden or on its sidewalk"
#     facts:
#       - id: "for-private-gain"
#         type: "yes-no"
#         label: "it is for someone’s own gain or convenience:
#           parking a vehicle, storing furniture or goods,
#           selling for their own profit, keeping animals that live there,
#           or living there"
#         negative: "it is for no one’s own gain or convenience"
#     requirements:
#       - id: "for-private-gain"
#         condition:
#           match: "all"
#           tests: [{fact: "for-private-gain", is: false}]
#         reason: "A garden is for the public, never anyone’s own gain
#           or convenience."
#     bindsFollowers: true
package handbook.mlt.policies["no-private-use"]

import rego.v1

# METADATA
# title: "No private use"
# description: >-
#   An activity may take place in a garden or on its sidewalk only
#   if it is for no one’s own gain or convenience.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "for-private-gain"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement": ["no-private-use"]
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-private-gain: whether it is for someone’s own gain or convenience:
# parking a vehicle, storing furniture or goods, selling for their own profit,
# keeping animals that live there, or living there; true or false
told_fact("for-private-gain") := input.facts["for-private-gain"] if is_boolean(input.facts["for-private-gain"])

fact_pairs contains ["for-private-gain", value] if value := told_fact("for-private-gain")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["for-private-gain"] if not "for-private-gain" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is for no one’s own gain or convenience
met contains "for-private-gain" if facts["for-private-gain"] == false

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
#     "for-private-gain": "A garden is for the public,
#       never anyone’s own gain or convenience."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
