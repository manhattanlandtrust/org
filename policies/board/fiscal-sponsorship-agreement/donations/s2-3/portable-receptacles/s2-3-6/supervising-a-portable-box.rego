# METADATA
# title: "Supervising a portable box"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#supervising-a-portable-box"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "supervising-a-portable-box"
#     title: "Supervising a portable box"
#     comments: "file://./comments.md#supervising-a-portable-box"
#     kind: "permission"
#     topic: "money"
#     subject: "A portable donation box at an event"
#     verb: "is"
#     action: "supervised"
#     facts:
#       - id: "supervised"
#         type: "yes-no"
#         label: "a Garden member watches it at all times"
#         negative: "it is left alone at times"
#     requirements:
#       - id: "supervised"
#         condition: {match: "all", tests: [{fact: "supervised", is: true}]}
#         reason: "A Garden member supervises it at all times."
#     bindsFollowers: true
package handbook.mlt.policies["supervising-a-portable-box"]

import rego.v1

# METADATA
# title: "Supervising a portable box"
# description: >-
#   A portable donation box at an event is supervised only
#   if a Garden member watches it at all times.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "supervised"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "supervising-a-portable-box"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# supervised: whether a Garden member watches it at all times; true or false
told_fact("supervised") := input.facts.supervised if is_boolean(input.facts.supervised)

fact_pairs contains ["supervised", value] if value := told_fact("supervised")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["supervised"] if not "supervised" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a Garden member watches it at all times
met contains "supervised" if facts.supervised == true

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
#   reason_words: {supervised: "A Garden member supervises it at all times."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
