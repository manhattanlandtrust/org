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
#       - id: "public"
#         type: "yes-no"
#         label: "it is for no one’s own gain or convenience"
#         negative: "it is for someone’s own gain or convenience"
#         policy: "no-private-use"
#       - id: "sober"
#         type: "yes-no"
#         label: "no alcohol is drunk, made or sold"
#         negative: "alcohol is drunk, made or sold"
#         policy: "no-alcohol-in-a-garden"
#       - id: "lawful"
#         type: "yes-no"
#         label: "it is neither illegal nor a nuisance"
#         negative: "it is illegal, or a nuisance"
#         policy: "nothing-illegal-in-a-garden"
#     requirements:
#       - id: "public"
#         condition: {match: "all", tests: [{fact: "public", is: true}]}
#         reason: "A garden is for the public, never anyone’s own gain
#           or convenience."
#       - id: "sober"
#         condition: {match: "all", tests: [{fact: "sober", is: true}]}
#         reason: "No alcohol is drunk, made or sold in a garden
#           or on its sidewalk."
#       - id: "lawful"
#         condition: {match: "all", tests: [{fact: "lawful", is: true}]}
#         reason: "Nothing illegal, and no nuisance, in a garden."
#     standard: "operations.fairgarden.org/policies/space-use"
#     bindsFollowers: true
package handbook.mlt.policies["using-the-garden"]

import data.handbook.mlt.policies["no-alcohol-in-a-garden"] as no_alcohol_in_a_garden
import data.handbook.mlt.policies["no-private-use"] as no_private_use
import data.handbook.mlt.policies["nothing-illegal-in-a-garden"] as nothing_illegal_in_a_garden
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
#     - "public"
#     - "sober"
#     - "lawful"
#   answered_by:
#     public: "no-private-use"
#     sober: "no-alcohol-in-a-garden"
#     lawful: "nothing-illegal-in-a-garden"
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
# public: whether it is for no one’s own gain or convenience; true or false
# sober: whether no alcohol is drunk, made or sold; true or false
# lawful: whether it is neither illegal nor a nuisance; true or false
told_fact("public") := input.facts.public if is_boolean(input.facts.public)

told_fact("sober") := input.facts.sober if is_boolean(input.facts.sober)

told_fact("lawful") := input.facts.lawful if is_boolean(input.facts.lawful)

fact_pairs contains [id, value] if {
	some id in ["public", "sober", "lawful"]
	value := told_fact(id)
}

# Not told: what no-private-use answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["public", no_private_use.decision.allow] if {
	not told_yes_no("public")
	count(no_private_use.decision.missing) == 0
}

# Not told: what no-alcohol-in-a-garden answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["sober", no_alcohol_in_a_garden.decision.allow] if {
	not told_yes_no("sober")
	count(no_alcohol_in_a_garden.decision.missing) == 0
}

# Not told: what nothing-illegal-in-a-garden answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["lawful", nothing_illegal_in_a_garden.decision.allow] if {
	not told_yes_no("lawful")
	count(nothing_illegal_in_a_garden.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["public", "sober", "lawful"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is for no one’s own gain or convenience
met contains "public" if facts.public == true

# (b) no alcohol is drunk, made or sold
met contains "sober" if facts.sober == true

# (c) it is neither illegal nor a nuisance
met contains "lawful" if facts.lawful == true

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
#     sober: "No alcohol is drunk, made or sold in a garden or on its sidewalk."
#     lawful: "Nothing illegal, and no nuisance, in a garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
