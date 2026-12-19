# METADATA
# title: "Opening a sub-account"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#opening-a-sub-account"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "opening-a-sub-account"
#     title: "Opening a sub-account"
#     comments: "file://./comments.md#opening-a-sub-account"
#     kind: "permission"
#     topic: "money"
#     subject: "A sub-account for a garden"
#     action: "be opened"
#     facts:
#       - id: "found-ready"
#         type: "yes-no"
#         label: "MLT has determined the garden is ready"
#         negative: "MLT has not determined the garden is ready"
#       - id: "in-mlts-name"
#         type: "yes-no"
#         label: "it is in MLT’s name, for the garden’s charitable use"
#         negative: "it is in the garden’s own name"
#     requirements:
#       - id: "ready"
#         condition: {match: "all", tests: [{fact: "found-ready", is: true}]}
#         reason: "MLT opens one when it determines the garden is ready."
#       - id: "name"
#         condition: {match: "all", tests: [{fact: "in-mlts-name", is: true}]}
#         reason: "It is in MLT’s name."
#     bindsFollowers: true
package handbook.mlt.policies["opening-a-sub-account"]

import rego.v1

# METADATA
# title: "Opening a sub-account"
# description: >-
#   A sub-account for a garden may be opened only if all of these are true:
#
#   (a) MLT has determined the garden is ready;
#
#   (b) it is in MLT’s name, for the garden’s charitable use.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "found-ready"
#     - "in-mlts-name"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "opening-a-sub-account"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# found-ready: whether MLT has determined the garden is ready; true or false
# in-mlts-name: whether it is in MLT’s name, for the garden’s charitable use;
# true or false
told_fact("found-ready") := input.facts["found-ready"] if is_boolean(input.facts["found-ready"])

told_fact("in-mlts-name") := input.facts["in-mlts-name"] if is_boolean(input.facts["in-mlts-name"])

fact_pairs contains [id, value] if {
	some id in ["found-ready", "in-mlts-name"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["found-ready", "in-mlts-name"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT has determined the garden is ready
met contains "ready" if facts["found-ready"] == true

# (b) it is in MLT’s name, for the garden’s charitable use
met contains "name" if facts["in-mlts-name"] == true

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
#     ready: "MLT opens one when it determines the garden is ready."
#     name: "It is in MLT’s name."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
