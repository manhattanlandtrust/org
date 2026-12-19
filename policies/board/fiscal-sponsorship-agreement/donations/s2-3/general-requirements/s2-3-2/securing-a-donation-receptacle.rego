# METADATA
# title: "Securing a donation receptacle"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#securing-a-donation-receptacle"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "securing-a-donation-receptacle"
#     title: "Securing a donation receptacle"
#     comments: "file://./comments.md#securing-a-donation-receptacle"
#     kind: "permission"
#     topic: "money"
#     subject: "A donation receptacle"
#     verb: "is"
#     action: "secure"
#     facts:
#       - id: "lockable"
#         type: "yes-no"
#         label: "it locks"
#         negative: "it does not lock"
#       - id: "keys-with-authorized"
#         type: "yes-no"
#         label: "only authorized people hold its keys"
#         negative: "others hold its keys"
#     requirements:
#       - id: "lockable"
#         condition: {match: "all", tests: [{fact: "lockable", is: true}]}
#         reason: "It must be lockable."
#       - id: "keys"
#         condition:
#           match: "all"
#           tests: [{fact: "keys-with-authorized", is: true}]
#         reason: "Only authorized people hold its keys."
#     bindsFollowers: true
package handbook.mlt.policies["securing-a-donation-receptacle"]

import rego.v1

# METADATA
# title: "Securing a donation receptacle"
# description: >-
#   A donation receptacle is secure only if all of these are true:
#
#   (a) it locks;
#
#   (b) only authorized people hold its keys.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "lockable"
#     - "keys-with-authorized"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "securing-a-donation-receptacle"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# lockable: whether it locks; true or false
# keys-with-authorized: whether only authorized people hold its keys;
# true or false
told_fact("lockable") := input.facts.lockable if is_boolean(input.facts.lockable)

told_fact("keys-with-authorized") := input.facts["keys-with-authorized"] if {
	is_boolean(input.facts["keys-with-authorized"])
}

fact_pairs contains [id, value] if {
	some id in ["lockable", "keys-with-authorized"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["lockable", "keys-with-authorized"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it locks
met contains "lockable" if facts.lockable == true

# (b) only authorized people hold its keys
met contains "keys" if facts["keys-with-authorized"] == true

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
#     lockable: "It must be lockable."
#     keys: "Only authorized people hold its keys."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
