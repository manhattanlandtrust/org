# METADATA
# title: "Using the garden"
# description: >-
#   A community garden is for the public, not for anyone’s own gain
#   or convenience, and MLT answers for what happens on its land.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-the-garden"
#     title: "Using the garden"
#     comments: "file://./comments.md#using-the-garden"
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
#       - id: "alcohol"
#         type: "yes-no"
#         label: "alcohol is drunk, made or sold"
#         negative: "no alcohol is drunk, made or sold"
#       - id: "illegal-or-nuisance"
#         type: "yes-no"
#         label: "it is illegal, or a nuisance such as drugs,
#           gambling or loud music"
#         negative: "it is neither illegal nor a nuisance"
#     requirements:
#       - id: "public"
#         condition:
#           match: "all"
#           tests: [{fact: "for-private-gain", is: false}]
#         reason: "A garden is for the public, never anyone’s own gain
#           or convenience."
#       - id: "no-alcohol"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "No alcohol is drunk, made or sold in a garden
#           or on its sidewalk."
#       - id: "lawful"
#         condition:
#           match: "all"
#           tests: [{fact: "illegal-or-nuisance", is: false}]
#         reason: "Nothing illegal, and no nuisance, in a garden."
#     standard: "operations.fairgarden.org/policies/space-use"
#     bindsFollowers: true
package handbook.mlt.policies["using-the-garden"]

import rego.v1

# METADATA
# title: "Using the garden"
# description: >-
#   An activity may take place in a garden or on its sidewalk only
#   if all of these are true:
#
#   (a) it is for no one’s own gain or convenience;
#
#   (b) no alcohol is drunk, made or sold;
#
#   (c) it is neither illegal nor a nuisance.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "for-private-gain"
#     - "alcohol"
#     - "illegal-or-nuisance"
#   standard: "operations.fairgarden.org/policies/space-use"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/space-use"
#       - "using-the-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-private-gain: whether it is for someone’s own gain or convenience:
# parking a vehicle, storing furniture or goods, selling for their own profit,
# keeping animals that live there, or living there; true or false
# alcohol: whether alcohol is drunk, made or sold; true or false
# illegal-or-nuisance: whether it is illegal, or a nuisance such as drugs,
# gambling or loud music; true or false
told_fact("for-private-gain") := input.facts["for-private-gain"] if is_boolean(input.facts["for-private-gain"])

told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("illegal-or-nuisance") := input.facts["illegal-or-nuisance"] if is_boolean(input.facts["illegal-or-nuisance"])

fact_pairs contains [id, value] if {
	some id in ["for-private-gain", "alcohol", "illegal-or-nuisance"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["for-private-gain", "alcohol", "illegal-or-nuisance"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is for no one’s own gain or convenience
met contains "public" if facts["for-private-gain"] == false

# (b) no alcohol is drunk, made or sold
met contains "no-alcohol" if facts.alcohol == false

# (c) it is neither illegal nor a nuisance
met contains "lawful" if facts["illegal-or-nuisance"] == false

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
#     public: "A garden is for the public, never anyone’s own gain
#       or convenience."
#     "no-alcohol": "No alcohol is drunk, made or sold in a garden
#       or on its sidewalk."
#     lawful: "Nothing illegal, and no nuisance, in a garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
