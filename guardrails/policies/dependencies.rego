# Dependency change rules: a Policy Gate (P8) that checks every version change
# an agent proposes against the allowed upgrade range, license and provenance.
package deps.upgrade

# Input, built by plain automation from the lockfile diff and the SBOM. A new
# dependency has no "from":
# {
#   "changes": [{
#     "name": "example-lib", "from": "2.4.1", "to": "2.4.3",
#     "license": "Apache-2.0", "provenance_verified": true
#   }]
# }

allowed_licenses := {"Apache-2.0", "MIT", "BSD-2-Clause", "BSD-3-Clause", "ISC"}

major(v) := to_number(split(v, ".")[0])

minor(v) := to_number(split(v, ".")[1])

# Rules and messages read fields through object.get. A missing field passed
# to sprintf, to a function or to "in" leaves the whole rule undefined, even
# under "not", and an undefined deny rule lets the change through.
label(c) := object.get(c, "name", "unnamed package")

deny contains "input has no list of changes" if not is_array(object.get(input, "changes", null))

deny contains "a change has no package name" if {
	some c in input.changes
	not is_string(object.get(c, "name", null))
}

deny contains msg if {
	some c in input.changes
	not semver.is_valid(object.get(c, "to", ""))
	msg := sprintf("%s: target version %q is missing or not a valid semantic version", [label(c), object.get(c, "to", "")])
}

deny contains msg if {
	some c in input.changes
	object.get(c, "from", null) != null
	not semver.is_valid(c.from)
	msg := sprintf("%s: current version %q is not a valid semantic version", [label(c), c.from])
}

deny contains msg if {
	some c in input.changes
	semver.is_valid(c.from)
	semver.is_valid(c.to)
	semver.compare(c.to, c.from) < 0
	msg := sprintf("%s: %s to %s is a downgrade", [label(c), c.from, c.to])
}

deny contains msg if {
	some c in input.changes
	semver.is_valid(c.from)
	semver.is_valid(c.to)
	major(c.to) > major(c.from)
	msg := sprintf("%s: %s to %s crosses a major version; route it to a person", [label(c), c.from, c.to])
}

# Below 1.0.0, semantic versioning allows a breaking change in any release,
# so a minor bump there gets the same review as a major one.
deny contains msg if {
	some c in input.changes
	semver.is_valid(c.from)
	semver.is_valid(c.to)
	major(c.from) == 0
	major(c.to) == 0
	minor(c.to) > minor(c.from)
	msg := sprintf("%s: %s to %s changes the minor version of a 0.x release; route it to a person", [label(c), c.from, c.to])
}

deny contains msg if {
	some c in input.changes
	not object.get(c, "license", "") in allowed_licenses
	msg := sprintf("%s: license %q is missing or not on the allowlist", [label(c), object.get(c, "license", "")])
}

deny contains msg if {
	some c in input.changes
	object.get(c, "provenance_verified", false) != true
	msg := sprintf("%s %s: no verified provenance attestation", [label(c), object.get(c, "to", "")])
}
