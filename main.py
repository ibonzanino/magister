from fastapi import FastAPI, Request, Response, Depends
from fastapi.responses import HTMLResponse, RedirectResponse, JSONResponse
from fastapi.templating import Jinja2Templates
from fastapi.staticfiles import StaticFiles
from itsdangerous import URLSafeSerializer
import mysql.connector
import hashlib

DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "",
    "database": "escola_db",
}

def get_db_connection():
    return mysql.connector.connect(**DB_CONFIG)

def verificar_usuario(login: str, senha: str):
    senha_md5 = hashlib.md5(senha.encode()).hexdigest()
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM Users WHERE user = %s AND senha_hash = %s", (login, senha_md5))
    usuario = cursor.fetchone()
    cursor.close()
    conn.close()
    return usuario

app = FastAPI()
SECRET_KEY = "minha_chave_super_secreta"
serializer = URLSafeSerializer(SECRET_KEY)

app.mount("/paginas", StaticFiles(directory="paginas"), name="paginas")
paginas = Jinja2Templates(directory="paginas")

def get_session(request: Request):
    cookie = request.cookies.get("session")
    if cookie:
        try:
            data = serializer.loads(cookie)
            return data
        except Exception:
            return {}
    return {}

@app.get("/", response_class=HTMLResponse)
async def index(request: Request, session: dict = Depends(get_session)):
    if not session.get("usuario"):
        return paginas.TemplateResponse("index.html", {"request": request})
    else:
        return paginas.TemplateResponse("login_sucesso.html", {"request": request, "usuario": session.get("usuario")})

@app.post("/realizar_login")
async def login(request: Request):
    form = await request.form()
    user = form.get("usuario")
    passw = form.get("senha")

    if verificar_usuario(user, passw):
        session_data = {"usuario": user}
        cookie_value = serializer.dumps(session_data)
        response = RedirectResponse(url="/", status_code=303)
        response.set_cookie(key="session", value=cookie_value, httponly=True)
        return response
    else:
        return paginas.TemplateResponse("login_falha.html", {"request": request})

@app.get("/logout")
def logout(response: Response):
    response = RedirectResponse(url="/", status_code=303)
    response.delete_cookie("session")
    return response

@app.get("/listar_alunos", response_class=HTMLResponse)
def listar_alunos(request: Request, session: dict = Depends(get_session)):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM Aluno ORDER BY nome")
    alunos = cursor.fetchall()
    cursor.close()
    conn.close()
    return paginas.TemplateResponse("listar_alunos.html", {"request": request, "alunos": alunos})

@app.get("/listar_professores", response_class=HTMLResponse)
def listar_professores(request: Request, session: dict = Depends(get_session)):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM Professor ORDER BY nome")
    professores = cursor.fetchall()
    cursor.close()
    conn.close()
    return paginas.TemplateResponse("listar_professores.html", {"request": request, "professores": professores})

# Relatório: disciplinas -> lista disciplinas, alunos matriculados e notas
@app.get("/relatorios/disciplinas", response_class=HTMLResponse)
def rel_disciplinas(request: Request, session: dict = Depends(get_session)):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    # Buscar disciplinas
    cursor.execute("""
        SELECT d.id_disciplina, d.nome AS disciplina, d.horario, p.nome AS professor
        FROM Disciplina d
        LEFT JOIN Professor p ON d.id_professor_ministrante = p.id_professor
        ORDER BY d.nome
    """)
    disciplinas = cursor.fetchall()

    # Para cada disciplina, buscar alunos e notas
    for d in disciplinas:
        cursor.execute("""
            SELECT a.id_aluno, a.nome AS aluno, m.nota1, m.nota2, m.nota3, m.nota4
            FROM Matricula m
            JOIN Aluno a ON m.id_aluno = a.id_aluno
            WHERE m.id_disciplina = %s
            ORDER BY a.nome
        """, (d["id_disciplina"],))
        alunos = cursor.fetchall()
        d["alunos"] = alunos

    cursor.close()
    conn.close()
    return paginas.TemplateResponse("rel_disciplinas.html", {"request": request, "disciplinas": disciplinas})

# Relatório: atestado de matrícula para um aluno (exibe disciplinas, notas e média)
@app.get("/relatorios/aluno", response_class=HTMLResponse)
def selecionar_aluno(request: Request, session: dict = Depends(get_session)):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT id_aluno, nome FROM Aluno ORDER BY nome")
    alunos = cursor.fetchall()
    cursor.close()
    conn.close()
    return paginas.TemplateResponse("selecionar_aluno.html", {"request": request, "alunos": alunos})

@app.get("/relatorios/aluno/{id_aluno}", response_class=HTMLResponse)
def rel_aluno(request: Request, id_aluno: int, session: dict = Depends(get_session)):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT a.id_aluno, a.nome AS aluno, d.id_disciplina, d.nome AS disciplina,
               m.nota1, m.nota2, m.nota3, m.nota4, p.nome AS professor
        FROM Matricula m
        JOIN Aluno a ON m.id_aluno = a.id_aluno
        JOIN Disciplina d ON m.id_disciplina = d.id_disciplina
        LEFT JOIN Professor p ON d.id_professor_ministrante = p.id_professor
        WHERE a.id_aluno = %s
        ORDER BY d.nome
    """, (id_aluno,))
    registros = cursor.fetchall()

    # calcular média e situação
    for r in registros:
        notas = [r.get('nota1'), r.get('nota2'), r.get('nota3'), r.get('nota4')]
        notas_validas = [n for n in notas if n is not None]
        if notas_validas:
            media = sum(notas_validas) / len(notas_validas)
            r['media'] = round(media, 2)
            r['situacao'] = 'Aprovado' if r['media'] >= 6.0 else 'Reprovado'
        else:
            r['media'] = None
            r['situacao'] = 'Sem notas lançadas'
    cursor.close()
    conn.close()

    # pegar nome do aluno para o cabeçalho (se houver registros)
    aluno_nome = registros[0]['aluno'] if registros else None
    return paginas.TemplateResponse("rel_aluno.html", {"request": request, "registros": registros, "aluno_nome": aluno_nome})

# Rotas API simples (JSON)
@app.get('/api/alunos')
def api_alunos():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute('SELECT * FROM Aluno ORDER BY nome')
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return JSONResponse(content=data)

@app.get('/api/professores')
def api_professores():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute('SELECT * FROM Professor ORDER BY nome')
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return JSONResponse(content=data)
