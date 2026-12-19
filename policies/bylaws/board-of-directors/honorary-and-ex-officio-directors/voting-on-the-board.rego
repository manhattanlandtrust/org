# METADATA
# title: "Voting on the Board"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#voting-on-the-board"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "voting-on-the-board"
#     title: "Voting on the Board"
#     comments: "file://./comments.md#voting-on-the-board"
#     kind: "permission"
#     topic: "voting"
#     subject: "Someone at a Board meeting"
#     action: "vote"
#     facts:
#       - id: "is-director"
#         type: "yes-no"
#         label: "they are a Director"
#         negative: "they are not a Director"
#       - id: "honorary"
#         type: "yes-no"
#         label: "they are an Honorary or Ex-Officio Director"
#         negative: "they are not an Honorary or Ex-Officio Director"
#     requirements:
#       - id: "director"
#         condition: {match: "all", tests: [{fact: "is-director", is: true}]}
#         reason: "Only Directors vote at the Board."
#       - id: "not-honorary"
#         condition: {match: "all", tests: [{fact: "honorary", is: false}]}
#         reason: "Honorary and Ex-Officio Directors do not vote."
#     setBy: ["the-boards-honorary-directors"]
package handbook.mlt.policies["voting-on-the-board"]

import rego.v1

# METADATA
# title: "Voting on the Board"
# description: >-
#   Someone at a Board meeting may vote only if all of these are true:
#
#   (a) they are a Director;
#
#   (b) they are not an Honorary or Ex-Officio Director.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "is-director"
#     - "honorary"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-director: whether they are a Director; true or false
# honorary: whether they are an Honorary or Ex-Officio Director; true or false
told_fact("is-director") := input.facts["is-director"] if is_boolean(input.facts["is-director"])

told_fact("honorary") := input.facts.honorary if is_boolean(input.facts.honorary)

fact_pairs contains [id, value] if {
	some id in ["is-director", "honorary"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["is-director", "honorary"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a Director
met contains "director" if facts["is-director"] == true

# (b) they are not an Honorary or Ex-Officio Director
met contains "not-honorary" if facts.honorary == false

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
#     director: "Only Directors vote at the Board."
#     "not-honorary": "Honorary and Ex-Officio Directors do not vote."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
