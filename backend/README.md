# SkyLink backend

```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt
uvicorn app.main:app --reload
```
- Docs and a clickable admin UI: http://localhost:8000/docs
- Public network: http://localhost:8000/api/v1/network
- Admin calls need header `X-Admin-Key: dev-admin-key` (dev stub). In /docs, add it as a header parameter when you try an admin endpoint.
- Tests: `pytest`
- Data lives in `skylink.db` (ignored by git). Delete it to re-seed.
