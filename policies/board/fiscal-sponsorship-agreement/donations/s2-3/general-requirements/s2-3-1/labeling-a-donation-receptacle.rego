# METADATA
# title: "Labeling a donation receptacle"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#labeling-a-donation-receptacle"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "labeling-a-donation-receptacle"
#     title: "Labeling a donation receptacle"
#     comments: "file://./comments.md#labeling-a-donation-receptacle"
#     kind: "permission"
#     topic: "money"
#     subject: "A donation receptacle"
#     verb: "is"
#     action: "labeled as it should be"
#     facts:
#       - id: "labeled"
#         type: "yes-no"
#         label: "it says donations are made to The Manhattan Land Trust for the
#           benefit of the garden"
#         negative: "it does not say who the donations are for"
#     requirements:
#       - id: "labeled"
#         condition: {match: "all", tests: [{fact: "labeled", is: true}]}
#         reason: "It is labeled as the Charities Bureau’s guidelines ask."
#     bindsFollowers: true
package handbook.mlt.policies["labeling-a-donation-receptacle"]

import rego.v1

# METADATA
# title: "Labeling a donation receptacle"
# description: >-
#   A donation receptacle is labeled as it should be only
#   if it says donations are made to The Manhattan Land Trust for the benefit of
#   the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "labeled"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "labeling-a-donation-receptacle"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# labeled: whether it says donations are made to The Manhattan Land Trust for
# the benefit of the garden; true or false
told_fact("labeled") := input.facts.labeled if is_boolean(input.facts.labeled)

fact_pairs contains ["labeled", value] if value := told_fact("labeled")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["labeled"] if not "labeled" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it says donations are made to The Manhattan Land Trust for the benefit of
#     the garden
met contains "labeled" if facts.labeled == true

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
#     labeled: "It is labeled as the Charities Bureau’s guidelines ask."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
