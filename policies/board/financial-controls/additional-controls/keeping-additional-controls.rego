# METADATA
# title: "Keeping additional controls"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-additional-controls"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-additional-controls"
#     title: "Keeping additional controls"
#     comments: "file://./comments.md#keeping-additional-controls"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     verb: "is"
#     action: "keeping the extra controls MLT set"
#     facts:
#       - id: "keeps-them"
#         type: "yes-no"
#         label: "it keeps every extra measure the form lists"
#         negative: "it ignores one"
#     requirements:
#       - id: "keeps-them"
#         condition: {match: "all", tests: [{fact: "keeps-them", is: true}]}
#         reason: "MLT may require extra measures."
#     bindsFollowers: true
package handbook.mlt.policies["keeping-additional-controls"]

import rego.v1

# METADATA
# title: "Keeping additional controls"
# description: >-
#   A garden is keeping the extra controls MLT set only
#   if it keeps every extra measure the form lists.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "keeps-them"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# keeps-them: whether it keeps every extra measure the form lists; true or false
told_fact("keeps-them") := input.facts["keeps-them"] if is_boolean(input.facts["keeps-them"])

fact_pairs contains ["keeps-them", value] if value := told_fact("keeps-them")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["keeps-them"] if not "keeps-them" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it keeps every extra measure the form lists
met contains "keeps-them" if facts["keeps-them"] == true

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
#   reason_words: {"keeps-them": "MLT may require extra measures."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
