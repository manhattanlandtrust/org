# METADATA
# title: "The scope of a garden’s activities"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-scope-of-a-gardens-activities"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-scope-of-a-gardens-activities"
#     title: "The scope of a garden’s activities"
#     comments: "file://./comments.md#the-scope-of-a-gardens-activities"
#     kind: "permission"
#     topic: "events"
#     subject: "A garden activity"
#     verb: "is"
#     action: "within this Agreement"
#     facts:
#       - id: "furthers-mission"
#         type: "yes-no"
#         label: "it furthers community gardening or environmental stewardship"
#         negative: "it furthers neither"
#     requirements:
#       - id: "mission"
#         condition:
#           match: "all"
#           tests: [{fact: "furthers-mission", is: true}]
#         reason: "Every activity furthers MLT’s charitable mission."
#     bindsFollowers: true
package handbook.mlt.policies["the-scope-of-a-gardens-activities"]

import rego.v1

# METADATA
# title: "The scope of a garden’s activities"
# description: >-
#   A garden activity is within this Agreement only
#   if it furthers community gardening or environmental stewardship.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "furthers-mission"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "the-scope-of-a-gardens-activities"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# furthers-mission: whether it furthers community gardening
# or environmental stewardship; true or false
told_fact("furthers-mission") := input.facts["furthers-mission"] if is_boolean(input.facts["furthers-mission"])

fact_pairs contains ["furthers-mission", value] if value := told_fact("furthers-mission")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["furthers-mission"] if not "furthers-mission" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it furthers community gardening or environmental stewardship
met contains "mission" if facts["furthers-mission"] == true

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
#   reason_words: {mission: "Every activity furthers MLT’s charitable mission."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
