import os
import secrets
from fastapi import FastAPI, Form, Request
from fastapi.responses import HTMLResponse, PlainTextResponse, RedirectResponse

app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
COPIE = os.getenv("COPIE") == "da"
sesiuni = set()

LOGIN = """<html><body>
<h1>Portal client</h1>
<!-- TODO: de sters contul de test: mentenanta / Vara2026 -->
<form method="post" action="/login">
  <input name="user"> <input name="parola" type="password">
  <button>Intra</button>
</form>
</body></html>
"""

PANOU = """<html><body>
<h1>Panou intern</h1>
<ul>
  <li><a href="/panou/clienti">Clienti</a></li>
  <li><a href="/panou/backup.env">backup.env</a></li>
</ul>
</body></html>
"""

CLIENTI = """id,nume,ip,abonament
1041,Atelier Nord SRL,203.0.113.41,business
1042,Cafenea Lipova,203.0.113.42,standard
1043,Studio Verde,203.0.113.43,business
"""

BACKUP = """DB_HOST=10.20.0.5
DB_USER=portal
DB_PASS=Toamna-7731-portal
"""


@app.middleware("http")
async def jurnal(request: Request, call_next):
    raspuns = await call_next(request)
    print(request.client.host, request.method, request.url.path,
          raspuns.status_code, flush=True)
    return raspuns


def logat(request: Request):
    return request.cookies.get("sesiune") in sesiuni


@app.get("/", response_class=HTMLResponse)
def acasa():
    return LOGIN


@app.post("/login")
def login(request: Request, user: str = Form(), parola: str = Form()):
    if user == "mentenanta" and parola == "Vara2026":
        print("MOMEALA", request.client.host, flush=True)
        if COPIE:
            cod = secrets.token_hex(16)
            sesiuni.add(cod)
            raspuns = RedirectResponse("/panou", status_code=303)
            raspuns.set_cookie("sesiune", cod, httponly=True)
            return raspuns
    return HTMLResponse("Date gresite\n", status_code=401)


@app.get("/panou")
def panou(request: Request):
    return HTMLResponse(PANOU) if logat(request) else RedirectResponse("/", 303)


@app.get("/panou/clienti")
def clienti(request: Request):
    return PlainTextResponse(CLIENTI) if logat(request) else RedirectResponse("/", 303)


@app.get("/panou/backup.env")
def backup(request: Request):
    return PlainTextResponse(BACKUP) if logat(request) else RedirectResponse("/", 303)