package deps.upgrade_test

import data.deps.upgrade

change(fields) := object.union(
	{"name": "example-lib", "from": "2.4.1", "to": "2.4.3", "license": "MIT", "provenance_verified": true},
	fields,
)

denied(c) if count(upgrade.deny) > 0 with input as {"changes": [c]}

test_patch_allowed if {
	count(upgrade.deny) == 0 with input as {"changes": [change({})]}
}

test_new_dependency_allowed if {
	count(upgrade.deny) == 0 with input as {"changes": [object.remove(change({}), ["from"])]}
}

test_downgrade_denied if denied(change({"to": "2.4.0"}))

test_major_jump_denied if denied(change({"to": "3.0.0"}))

test_zero_minor_bump_denied if denied(change({"from": "0.4.2", "to": "0.5.0"}))

test_zero_patch_bump_allowed if {
	count(upgrade.deny) == 0 with input as {"changes": [change({"from": "0.4.2", "to": "0.4.3"})]}
}

test_license_off_allowlist_denied if denied(change({"license": "AGPL-3.0"}))

test_missing_license_denied if denied(object.remove(change({}), ["license"]))

test_missing_target_denied if denied(object.remove(change({}), ["to"]))

test_missing_name_denied if denied(object.remove(change({}), ["name"]))

test_missing_provenance_denied if denied(object.remove(change({}), ["provenance_verified"]))

test_missing_changes_denied if {
	count(upgrade.deny) > 0 with input as {}
}
