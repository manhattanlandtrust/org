# METADATA
# title: "Following MLT’s petty cash policies"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#following-mlts-petty-cash-policies"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "following-mlts-petty-cash-policies"
#     title: "Following MLT’s petty cash policies"
#     comments: "file://./comments.md#following-mlts-petty-cash-policies"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     verb: "is"
#     action: "following MLT’s petty cash policies"
#     facts:
#       - id: "complies"
#         type: "yes-no"
#         label: "it complies with each petty cash policy MLT has given it
#           notice of"
#         negative: "it does not comply with one it has had notice of"
#     requirements:
#       - id: "complies"
#         condition: {match: "all", tests: [{fact: "complies", is: true}]}
#         reason: "The Garden complies on receiving notice."
#     bindsFollowers: true
package handbook.mlt.policies["following-mlts-petty-cash-policies"]

import rego.v1

# METADATA
# title: "Following MLT’s petty cash policies"
# description: >-
#   A garden is following MLT’s petty cash policies only
#   if it complies with each petty cash policy MLT has given it notice of.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "complies"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "following-mlts-petty-cash-policies"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# complies: whether it complies with each petty cash policy MLT has given it
# notice of; true or false
told_fact("complies") := input.facts.complies if is_boolean(input.facts.complies)

fact_pairs contains ["complies", value] if value := told_fact("complies")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["complies"] if not "complies" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it complies with each petty cash policy MLT has given it notice of
met contains "complies" if facts.complies == true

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
#   reason_words: {complies: "The Garden complies on receiving notice."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
