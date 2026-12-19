# METADATA
# title: "An approved platform"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-approved-platform"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-approved-platform"
#     title: "An approved platform"
#     comments: "file://./comments.md#an-approved-platform"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     action: "collect donations on a website or app"
#     facts:
#       - id: "on-the-form"
#         type: "yes-no"
#         label: "the form lists it as approved"
#         negative: "the form does not list it"
#     requirements:
#       - id: "on-the-form"
#         condition: {match: "all", tests: [{fact: "on-the-form", is: true}]}
#         reason: "Only platforms MLT approved."
#     bindsFollowers: true
package handbook.mlt.policies["an-approved-platform"]

import rego.v1

# METADATA
# title: "An approved platform"
# description: >-
#   A garden may collect donations on a website or app only
#   if the form lists it as approved.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "on-the-form"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# on-the-form: whether the form lists it as approved; true or false
told_fact("on-the-form") := input.facts["on-the-form"] if is_boolean(input.facts["on-the-form"])

fact_pairs contains ["on-the-form", value] if value := told_fact("on-the-form")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["on-the-form"] if not "on-the-form" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the form lists it as approved
met contains "on-the-form" if facts["on-the-form"] == true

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
#   reason_words: {"on-the-form": "Only platforms MLT approved."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
