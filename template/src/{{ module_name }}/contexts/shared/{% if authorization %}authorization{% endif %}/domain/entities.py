"""Roles and what each of them may do — pure Python."""

from enum import StrEnum


class Role(StrEnum):
    ADMIN = "admin"
    MEMBER = "member"  # what a new user gets


# A permission is "<what>:<action>"; "*" grants every one. This is the single place that says
# who may do what: add the permissions of a new bounded context here.
ROLE_PERMISSIONS: dict[Role, frozenset[str]] = {
    Role.ADMIN: frozenset({"*"}),
    Role.MEMBER: frozenset({"dummies:read", "dummies:write"}),
}
