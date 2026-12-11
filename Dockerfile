FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-client \
    sshpass \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN pip install --no-cache-dir \
    fastapi \
    uvicorn \
    requests \
    netmiko \
    ncclient \
    xmltodict \
    ansible \
    ansible-pylibssh

COPY requirements.yml /app/requirements.yml
RUN ansible-galaxy collection install -r /app/requirements.yml -p /usr/share/ansible/collections

COPY src/ /app/src/
COPY playbooks/ /app/playbooks/
COPY inventories/ /app/inventories/
COPY logs/ /app/logs/

RUN useradd -m appuser && \
    mkdir -p /app/data/backups && \
    chown -R appuser:appuser /app

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8000/health || exit 1

CMD ["uvicorn", "src.app:app", "--host", "0.0.0.0", "--port", "8000"]



