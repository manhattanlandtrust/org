# METADATA
# title: "Failing to disclose a conflict"
# description: >-
#   Nobody is disciplined for a conflict of interest without being told why,
#   and heard.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#failing-to-disclose-a-conflict"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "failing-to-disclose-a-conflict"
#     title: "Failing to disclose a conflict"
#     comments: "file://./comments.md#failing-to-disclose-a-conflict"
#     kind: "permission"
#     topic: "conduct"
#     subject: "The Board or a committee"
#     action: "discipline a member for not disclosing a conflict of interest"
#     facts:
#       - id: "told-the-basis"
#         type: "yes-no"
#         label: "the member was told why it is believed they failed to
#           disclose one"
#         negative: "the member was not told why"
#       - id: "could-explain"
#         type: "yes-no"
#         label: "the member had the opportunity to explain"
#         negative: "the member had no opportunity to explain"
#       - id: "found-to-have-failed"
#         type: "yes-no"
#         label: "having heard them, and looked further as the circumstances
#           warrant, it determined they failed to disclose one"
#         negative: "it has not determined that they failed to disclose one"
#     requirements:
#       - id: "told-the-basis"
#         condition: {match: "all", tests: [{fact: "told-the-basis", is: true}]}
#         reason: "The member is informed of the basis for the belief
#           that they failed to disclose an actual or possible conflict."
#       - id: "could-explain"
#         condition: {match: "all", tests: [{fact: "could-explain", is: true}]}
#         reason: "The member is afforded an opportunity to explain the alleged
#           failure to disclose."
#       - id: "found-to-have-failed"
#         condition:
#           match: "all"
#           tests: [{fact: "found-to-have-failed", is: true}]
#         reason: "It takes disciplinary and corrective action,
#           including removal from the Board, once it determines the member
#           failed to disclose an actual or possible conflict."
package handbook.mlt.policies["failing-to-disclose-a-conflict"]

import rego.v1

# METADATA
# title: "Failing to disclose a conflict"
# description: >-
#   The Board or a committee may discipline a member for not disclosing a
#   conflict of interest only if all of these are true:
#
#   (a) the member was told why it is believed they failed to disclose one;
#
#   (b) the member had the opportunity to explain;
#
#   (c) having heard them, and looked further as the circumstances warrant,
#   it determined they failed to disclose one.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "told-the-basis"
#     - "could-explain"
#     - "found-to-have-failed"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# told-the-basis: whether the member was told why it is believed they failed to
# disclose one; true or false
# could-explain: whether the member had the opportunity to explain;
# true or false
# found-to-have-failed: whether having heard them,
# and looked further as the circumstances warrant,
# it determined they failed to disclose one; true or false
told_fact("told-the-basis") := input.facts["told-the-basis"] if is_boolean(input.facts["told-the-basis"])

told_fact("could-explain") := input.facts["could-explain"] if is_boolean(input.facts["could-explain"])

told_fact("found-to-have-failed") := input.facts["found-to-have-failed"] if {
	is_boolean(input.facts["found-to-have-failed"])
}

fact_pairs contains [id, value] if {
	some id in ["told-the-basis", "could-explain", "found-to-have-failed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["told-the-basis", "could-explain", "found-to-have-failed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the member was told why it is believed they failed to disclose one
met contains "told-the-basis" if facts["told-the-basis"] == true

# (b) the member had the opportunity to explain
met contains "could-explain" if facts["could-explain"] == true

# (c) having heard them, and looked further as the circumstances warrant,
#     it determined they failed to disclose one
met contains "found-to-have-failed" if facts["found-to-have-failed"] == true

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
#     "told-the-basis": "The member is informed of the basis for the belief
#       that they failed to disclose an actual or possible conflict."
#     "could-explain": "The member is afforded an opportunity to explain the
#       alleged failure to disclose."
#     "found-to-have-failed": "It takes disciplinary and corrective action,
#       including removal from the Board, once it determines the member failed
#       to disclose an actual or possible conflict."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
