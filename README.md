    # fastapi-escola-completo
    Projeto de exemplo com FastAPI + MySQL para gerenciar/alistar alunos, professores e relatórios de disciplinas e atestado de matrícula.

    ## Como usar

    1. Importar `database.sql` no MySQL para criar o banco `escola_db` e popular dados de exemplo.

    2. Ajustar `DB_CONFIG` em `main.py` se necessário.

    3. Instalar dependências e rodar:

```bash
python -m venv .venv
source .venv/bin/activate  # ou .\.venv\\Scripts\\activate no Windows
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

Acesse: http://127.0.0.1:8000

Usuários inseridos (senha em texto):
- admin / admin
- igor / (hash fornecido)
- judiy / (hash fornecido)
