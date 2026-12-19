# METADATA
# title: "Who is who in MLT"
# description: >-
#   MLT’s members are its gardens. A gardener has a say through the
#   Representative and Alternate the garden elects,
#   and the Board leads MLT apart from them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-is-who-in-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-is-who-in-mlt"
#     title: "Who is who in MLT"
#     comments: "file://./comments.md#who-is-who-in-mlt"
#     kind: "choice"
#     topic: "membership"
#     lead: "In MLT, a person is"
#     facts:
#       - id: "honorary"
#         type: "yes-no"
#         label: "the person is an Honorary or Ex-Officio Director"
#         negative: "the person is not an Honorary or Ex-Officio Director"
#       - id: "is-director"
#         type: "yes-no"
#         label: "the person is a Director"
#         negative: "the person is not a Director"
#       - id: "elected-representative"
#         type: "yes-no"
#         label: "the person’s garden elected them its Representative"
#         negative: "the person is not their garden’s Representative"
#       - id: "elected-alternate"
#         type: "yes-no"
#         label: "the person’s garden elected them its Alternate"
#         negative: "the person is not their garden’s Alternate"
#       - id: "is-gardener"
#         type: "yes-no"
#         label: "the person is a gardener of a Member Garden"
#         negative: "the person is not a gardener of a Member Garden"
#     outcomes:
#       - id: "honorary-director"
#         label: "an Honorary or Ex-Officio Director,
#           who takes part and does not vote"
#       - id: "director"
#         label: "a Director, who votes on the Board"
#       - id: "representative"
#         label: "a Representative, who votes for their garden at meetings of
#           the Members"
#       - id: "alternate"
#         label: "an Alternate, who votes for their garden
#           when its Representative cannot"
#       - id: "gardener"
#         label: "a gardener of a Member Garden, with no vote of their own"
#       - id: "public"
#         label: "a member of the public"
#     cases:
#       - id: "honorary"
#         condition: {match: "all", tests: [{fact: "honorary", is: true}]}
#         outcome: "honorary-director"
#       - id: "director"
#         condition: {match: "all", tests: [{fact: "is-director", is: true}]}
#         outcome: "director"
#       - id: "representative"
#         condition:
#           match: "all"
#           tests: [{fact: "elected-representative", is: true}]
#         outcome: "representative"
#       - id: "alternate"
#         condition:
#           match: "all"
#           tests: [{fact: "elected-alternate", is: true}]
#         outcome: "alternate"
#       - id: "gardener"
#         condition: {match: "all", tests: [{fact: "is-gardener", is: true}]}
#         outcome: "gardener"
#     otherwise: "public"
#     standard: "membership.fairgarden.org/policies/tier"
#     covers: "who-belongs"
package handbook.mlt.policies["who-is-who-in-mlt"]

import rego.v1

# METADATA
# title: "Who is who in MLT"
# description: >-
#   In MLT, a person is the first of these that applies:
#
#   (a) an Honorary or Ex-Officio Director, who takes part and does not vote,
#   if the person is an Honorary or Ex-Officio Director;
#
#   (b) a Director, who votes on the Board, if the person is a Director;
#
#   (c) a Representative, who votes for their garden at meetings of the Members,
#   if the person’s garden elected them its Representative;
#
#   (d) an Alternate, who votes for their garden when its Representative cannot,
#   if the person’s garden elected them its Alternate;
#
#   (e) a gardener of a Member Garden, with no vote of their own,
#   if the person is a gardener of a Member Garden;
#
#   (f) a member of the public, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "membership"
#   facts:
#     - "honorary"
#     - "is-director"
#     - "elected-representative"
#     - "elected-alternate"
#     - "is-gardener"
#   standard: "membership.fairgarden.org/policies/tier"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# honorary: whether the person is an Honorary or Ex-Officio Director;
# true or false
# is-director: whether the person is a Director; true or false
# elected-representative: whether the person’s garden elected them its
# Representative; true or false
# elected-alternate: whether the person’s garden elected them its Alternate;
# true or false
# is-gardener: whether the person is a gardener of a Member Garden;
# true or false
told_fact("honorary") := input.facts.honorary if is_boolean(input.facts.honorary)

told_fact("is-director") := input.facts["is-director"] if is_boolean(input.facts["is-director"])

told_fact("elected-representative") := input.facts["elected-representative"] if {
	is_boolean(input.facts["elected-representative"])
}

told_fact("elected-alternate") := input.facts["elected-alternate"] if is_boolean(input.facts["elected-alternate"])

told_fact("is-gardener") := input.facts["is-gardener"] if is_boolean(input.facts["is-gardener"])

fact_pairs contains [id, value] if {
	some id in ["honorary", "is-director", "elected-representative", "elected-alternate", "is-gardener"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["honorary", "is-director", "elected-representative", "elected-alternate", "is-gardener"]
	not id in told
]

# (a) an Honorary or Ex-Officio Director, who takes part and does not vote,
#     if the person is an Honorary or Ex-Officio Director
fits contains "honorary" if facts.honorary == true

# (b) a Director, who votes on the Board, if the person is a Director
fits contains "director" if facts["is-director"] == true

# (c) a Representative, who votes for their garden at meetings of the Members,
#     if the person’s garden elected them its Representative
fits contains "representative" if facts["elected-representative"] == true

# (d) an Alternate, who votes for their garden when its Representative cannot,
#     if the person’s garden elected them its Alternate
fits contains "alternate" if facts["elected-alternate"] == true

# (e) a gardener of a Member Garden, with no vote of their own,
#     if the person is a gardener of a Member Garden
fits contains "gardener" if facts["is-gardener"] == true

default first_fit := "public"

# The first case that fits is the answer, and otherwise the last.
first_fit := "honorary-director" if {
	"honorary" in fits
} else := "director" if {
	"director" in fits
} else := "representative" if {
	"representative" in fits
} else := "alternate" if {
	"alternate" in fits
} else := "gardener" if {
	"gardener" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"honorary-director": "an Honorary or Ex-Officio Director, who takes part and does not vote",
	"director": "a Director, who votes on the Board",
	"representative": "a Representative, who votes for their garden at meetings of the Members",
	"alternate": "an Alternate, who votes for their garden when its Representative cannot",
	"gardener": "a gardener of a Member Garden, with no vote of their own",
	"public": "a member of the public",
}
