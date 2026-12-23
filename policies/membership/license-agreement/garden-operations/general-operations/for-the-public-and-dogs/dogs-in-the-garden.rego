# METADATA
# title: "Dogs in the garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#dogs-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "dogs-in-the-garden"
#     title: "Dogs in the garden"
#     comments: "file://./comments.md#dogs-in-the-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A dog"
#     action: "visit the garden"
#     facts:
#       - id: "group-allows-dogs"
#         type: "yes-no"
#         label: "the garden group allows dogs to visit"
#         negative: "the garden group does not allow dogs to visit"
#       - id: "on-a-leash"
#         type: "yes-no"
#         label: "the dog’s guardian keeps it on a leash
#           and watches it all the time"
#         negative: "the dog is not on a leash, or not watched"
#       - id: "guardian-responsible"
#         type: "yes-no"
#         label: "the guardian accepts responsibility for any harm
#           or damage the dog does"
#         negative: "the guardian does not accept responsibility for harm
#           or damage the dog does"
#       - id: "cleans-up"
#         type: "yes-no"
#         label: "the guardian cleans up after the dog"
#         negative: "the guardian does not clean up after the dog"
#     requirements:
#       - id: "allowed"
#         condition:
#           match: "all"
#           tests: [{fact: "group-allows-dogs", is: true}]
#         reason: "Each garden group decides whether dogs may visit."
#       - id: "leash"
#         condition: {match: "all", tests: [{fact: "on-a-leash", is: true}]}
#         reason: "A dog stays on a leash, watched all the time."
#       - id: "responsible"
#         condition:
#           match: "all"
#           tests: [{fact: "guardian-responsible", is: true}]
#         reason: "Whoever brings a dog answers for any harm or damage it does."
#       - id: "clean"
#         condition: {match: "all", tests: [{fact: "cleans-up", is: true}]}
#         reason: "Whoever brings a dog cleans up after it."
#     standard: "operations.fairgarden.org/policies/animals"
#     bindsFollowers: true
package handbook.mlt.policies["dogs-in-the-garden"]

import rego.v1

# METADATA
# title: "Dogs in the garden"
# description: >-
#   A dog may visit the garden only if all of these are true:
#
#   (a) the garden group allows dogs to visit;
#
#   (b) the dog’s guardian keeps it on a leash and watches it all the time;
#
#   (c) the guardian accepts responsibility for any harm or damage the dog does;
#
#   (d) the guardian cleans up after the dog.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "group-allows-dogs"
#     - "on-a-leash"
#     - "guardian-responsible"
#     - "cleans-up"
#   standard: "operations.fairgarden.org/policies/animals"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/animals"
#       - "dogs-in-the-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# group-allows-dogs: whether the garden group allows dogs to visit;
# true or false
# on-a-leash: whether the dog’s guardian keeps it on a leash
# and watches it all the time; true or false
# guardian-responsible: whether the guardian accepts responsibility for any harm
# or damage the dog does; true or false
# cleans-up: whether the guardian cleans up after the dog; true or false
told_fact("group-allows-dogs") := input.facts["group-allows-dogs"] if is_boolean(input.facts["group-allows-dogs"])

told_fact("on-a-leash") := input.facts["on-a-leash"] if is_boolean(input.facts["on-a-leash"])

told_fact("guardian-responsible") := input.facts["guardian-responsible"] if {
	is_boolean(input.facts["guardian-responsible"])
}

told_fact("cleans-up") := input.facts["cleans-up"] if is_boolean(input.facts["cleans-up"])

fact_pairs contains [id, value] if {
	some id in ["group-allows-dogs", "on-a-leash", "guardian-responsible", "cleans-up"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["group-allows-dogs", "on-a-leash", "guardian-responsible", "cleans-up"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden group allows dogs to visit
met contains "allowed" if facts["group-allows-dogs"] == true

# (b) the dog’s guardian keeps it on a leash and watches it all the time
met contains "leash" if facts["on-a-leash"] == true

# (c) the guardian accepts responsibility for any harm or damage the dog does
met contains "responsible" if facts["guardian-responsible"] == true

# (d) the guardian cleans up after the dog
met contains "clean" if facts["cleans-up"] == true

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
#     allowed: "Each garden group decides whether dogs may visit."
#     leash: "A dog stays on a leash, watched all the time."
#     responsible: "Whoever brings a dog answers for any harm
#       or damage it does."
#     clean: "Whoever brings a dog cleans up after it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
