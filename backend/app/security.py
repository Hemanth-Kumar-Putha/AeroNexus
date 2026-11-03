import os
import secrets
from fastapi import Header, HTTPException


def require_admin(x_admin_key: str = Header(default="")):
    """DEV ONLY stub. Phase 3 replaces this with JWT + roles (RBAC)."""
    expected = os.getenv("ADMIN_KEY", "dev-admin-key")
    if not secrets.compare_digest(x_admin_key, expected):
        raise HTTPException(status_code=401, detail="Missing or wrong admin key.")
