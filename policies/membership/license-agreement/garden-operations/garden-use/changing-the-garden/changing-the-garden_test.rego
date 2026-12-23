# The examples of Changing the garden, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["changing-the-garden_test"]

import data.handbook.mlt.policies["changing-the-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies["space-changes"] as standard
import rego.v1

# Example: Building a tool shed
# The change is new construction: a casita, fence, path, patio, mural,
# permanent artwork, shed or gazebo and the height of the tree is 0 feet.
# The answer should be MLT’s Garden Operations Committee, before it is done.

# METADATA
# title: "Building a tool shed"
# custom:
#   example:
#     id: "a-shed"
#     title: "Building a tool shed"
#     facts: {change: "construction", "tree-height": 0}
#     expect: {outcome: "garden-operations"}
test_a_shed if {
	answer := policy.decision with input as {"facts": {"change": "construction", "tree-height": 0}}
	answer.outcome == "garden-operations"
}

# Example: Running a water line to the beds
# The change is putting in water, electricity or another utility
# and the height of the tree is 0 feet.
# The answer should be MLT’s Garden Operations Committee, before it is done.

# METADATA
# title: "Running a water line to the beds"
# custom:
#   example:
#     id: "water"
#     title: "Running a water line to the beds"
#     facts: {change: "utilities", "tree-height": 0}
#     expect: {outcome: "garden-operations"}
test_water if {
	answer := policy.decision with input as {"facts": {"change": "utilities", "tree-height": 0}}
	answer.outcome == "garden-operations"
}

# Example: Cutting down a 30-foot tree
# The change is cutting down a tree and the height of the tree is 30 feet.
# The answer should be MLT’s Garden Operations Committee, before it is done.

# METADATA
# title: "Cutting down a 30-foot tree"
# custom:
#   example:
#     id: "big-tree"
#     title: "Cutting down a 30-foot tree"
#     facts: {change: "tree", "tree-height": 30}
#     expect: {outcome: "garden-operations"}
test_big_tree if {
	answer := policy.decision with input as {"facts": {"change": "tree", "tree-height": 30}}
	answer.outcome == "garden-operations"
}

# Example: Cutting down a 12-foot tree
# The change is cutting down a tree and the height of the tree is 12 feet.
# The answer should be the garden group itself.

# METADATA
# title: "Cutting down a 12-foot tree"
# custom:
#   example:
#     id: "small-tree"
#     title: "Cutting down a 12-foot tree"
#     facts: {change: "tree", "tree-height": 12}
#     expect: {outcome: "garden-group"}
test_small_tree if {
	answer := policy.decision with input as {"facts": {"change": "tree", "tree-height": 12}}
	answer.outcome == "garden-group"
}

# Example: Taking down the old gazebo
# The change is taking down or substantially changing a structure that is there
# and the height of the tree is 0 feet.
# The answer should be MLT, in writing, before it is done.

# METADATA
# title: "Taking down the old gazebo"
# custom:
#   example:
#     id: "old-gazebo"
#     title: "Taking down the old gazebo"
#     facts: {change: "altering-a-structure", "tree-height": 0}
#     expect: {outcome: "mlt-in-writing"}
test_old_gazebo if {
	answer := policy.decision with input as {"facts": {"change": "altering-a-structure", "tree-height": 0}}
	answer.outcome == "mlt-in-writing"
}

# Example: A builder next door wants scaffolding over the garden
# The change is scaffolding hung over the garden from a building next to it
# and the height of the tree is 0 feet.
# The answer should be MLT, in writing, before it is done.

# METADATA
# title: "A builder next door wants scaffolding over the garden"
# custom:
#   example:
#     id: "scaffolding"
#     title: "A builder next door wants scaffolding over the garden"
#     facts: {change: "scaffolding", "tree-height": 0}
#     expect: {outcome: "mlt-in-writing"}
test_scaffolding if {
	answer := policy.decision with input as {"facts": {"change": "scaffolding", "tree-height": 0}}
	answer.outcome == "mlt-in-writing"
}

# Example: Roofers next door working from the garden
# The change is construction companies, contractors
# or construction workers coming in, or working from the garden’s sidewalk
# and the height of the tree is 0 feet.
# The answer should be MLT’s Executive Director or President, in writing,
# before anyone comes in.

# METADATA
# title: "Roofers next door working from the garden"
# custom:
#   example:
#     id: "contractors"
#     title: "Roofers next door working from the garden"
#     facts: {change: "contractors", "tree-height": 0}
#     expect: {outcome: "mlt-leadership"}
test_contractors if {
	answer := policy.decision with input as {"facts": {"change": "contractors", "tree-height": 0}}
	answer.outcome == "mlt-leadership"
}

# Example: New raised beds and benches
# The change is raised beds, tables, chairs, benches,
# trellises or ornaments and the height of the tree is 0 feet.
# The answer should be the garden group itself.

# METADATA
# title: "New raised beds and benches"
# custom:
#   example:
#     id: "benches"
#     title: "New raised beds and benches"
#     facts: {change: "furnishing", "tree-height": 0}
#     expect: {outcome: "garden-group"}
test_benches if {
	answer := policy.decision with input as {"facts": {"change": "furnishing", "tree-height": 0}}
	answer.outcome == "garden-group"
}

# Who it says decides in "Building a tool shed" still decides in the standard it
# answers, in turn with whoever an organization that follows these
# documents says.
test_a_shed_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change": "construction",
		"tree-height": 0,
	}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Running a water line to the beds" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_water_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"change": "utilities", "tree-height": 0}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Cutting down a 30-foot tree" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_big_tree_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"change": "tree", "tree-height": 30}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Cutting down a 12-foot tree" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_small_tree_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"change": "tree", "tree-height": 12}}]
	every answer in answers {
		approves(answer, "garden-group")
	}
}

# Who it says decides in "Taking down the old gazebo" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_old_gazebo_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change": "altering-a-structure",
		"tree-height": 0,
	}}]
	every answer in answers {
		approves(answer, "mlt-in-writing")
	}
}

# Who it says decides in "A builder next door wants scaffolding over the garden"
# still decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_scaffolding_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change": "scaffolding",
		"tree-height": 0,
	}}]
	every answer in answers {
		approves(answer, "mlt-in-writing")
	}
}

# Who it says decides in "Roofers next door working from the garden" still
# decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_contractors_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change": "contractors",
		"tree-height": 0,
	}}]
	every answer in answers {
		approves(answer, "mlt-leadership")
	}
}

# Who it says decides in "New raised beds and benches" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_benches_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change": "furnishing",
		"tree-height": 0,
	}}]
	every answer in answers {
		approves(answer, "garden-group")
	}
}

# Who it says decides in "Building a tool shed" still decides in the agreement
# it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_a_shed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "construction",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Running a water line to the beds" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_water_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "utilities",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Cutting down a 30-foot tree" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_big_tree_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "tree",
		"tree-height": 30,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "garden-operations")
	}
}

# Who it says decides in "Cutting down a 12-foot tree" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_small_tree_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "tree",
		"tree-height": 12,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "garden-group")
	}
}

# Who it says decides in "Taking down the old gazebo" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_old_gazebo_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "altering-a-structure",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "mlt-in-writing")
	}
}

# Who it says decides in "A builder next door wants scaffolding over the garden"
# still decides in the agreement it is a clause of,
# in turn with whoever an organization that follows these documents says.
test_scaffolding_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "scaffolding",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "mlt-in-writing")
	}
}

# Who it says decides in "Roofers next door working from the garden" still
# decides in the agreement it is a clause of, in turn with whoever an
# organization that follows these documents says.
test_contractors_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "contractors",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "mlt-leadership")
	}
}

# Who it says decides in "New raised beds and benches" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_benches_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"change": "furnishing",
		"tree-height": 0,
		"clause": "operations.fairgarden.org/policies/space-changes",
	}}]
	every answer in answers {
		approves(answer, "garden-group")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
