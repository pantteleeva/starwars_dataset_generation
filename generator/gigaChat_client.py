import json
import os
import re
import time
import uuid

import requests

DEFAULT_AUTH_URL = "https://ngw.devices.sberbank.ru:9443/api/v2/oauth"
DEFAULT_BASE_URL = "https://gigachat.devices.sberbank.ru/api/v1"
RETRY_STATUSES = (429, 500, 502, 503, 504)


class GigaChatError(RuntimeError):
    pass


def resolve_verify():
    bundle = os.environ.get("GIGACHAT_CA_BUNDLE")
    if bundle:
        return bundle
    if os.environ.get("GIGACHAT_VERIFY_SSL", "0").strip().lower() in ("0", "false", "no"):
        import urllib3

        urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
        return False
    return True


def extract_json_list(text):
    text = re.sub(r"```(?:json)?", "", text)
    start = text.find("[")
    end = text.rfind("]")
    if start == -1 or end <= start:
        return None
    try:
        data = json.loads(text[start:end + 1])
    except json.JSONDecodeError:
        return None
    return data if isinstance(data, list) else None


class GigaChatClient:
    def __init__(self, credentials= "", pause=0.3, timeout=120, max_retries=6):
        self.credentials = (credentials or os.environ.get("GIGACHAT_CREDENTIALS", "")).strip()
        if not self.credentials:
            raise GigaChatError("Не задан ключ API: установите переменную окружения GIGACHAT_CREDENTIALS")
        self.scope = os.environ.get("GIGACHAT_SCOPE", "GIGACHAT_API_PERS")
        self.model = os.environ.get("GIGACHAT_MODEL", "GigaChat")
        self.auth_url = os.environ.get("GIGACHAT_AUTH_URL", DEFAULT_AUTH_URL)
        self.base_url = os.environ.get("GIGACHAT_BASE_URL", DEFAULT_BASE_URL).rstrip("/")
        self.pause = pause
        self.timeout = timeout
        self.max_retries = max_retries
        self.session = requests.Session()
        self.session.verify = resolve_verify()
        self.token = None
        self.expires_at = 0.0

    @staticmethod
    def backoff(attempt):
        time.sleep(min(2 ** attempt, 30))

    def refresh_token(self):
        for attempt in range(self.max_retries):
            headers = {
                "Authorization": f"Basic {self.credentials}",
                "RqUID": str(uuid.uuid4()),
                "Content-Type": "application/x-www-form-urlencoded",
                "Accept": "application/json",
            }
            try:
                resp = self.session.post(
                    self.auth_url, headers=headers, data={"scope": self.scope}, timeout=self.timeout
                )
            except requests.RequestException:
                self.backoff(attempt)
                continue
            if resp.status_code in RETRY_STATUSES:
                self.backoff(attempt)
                continue
            if resp.status_code != 200:
                raise GigaChatError(f"Ошибка авторизации {resp.status_code}: {resp.text[:200]}")
            payload = resp.json()
            self.token = payload["access_token"]
            expires = payload.get("expires_at")
            self.expires_at = expires / 1000 if expires else time.time() + 1500
            return
        raise GigaChatError("Не удалось получить токен доступа")

    def chat(self, prompt, system=None, temperature=0.9, max_tokens=2500):
        messages = []
        if system:
            messages.append({"role": "system", "content": system})
        messages.append({"role": "user", "content": prompt})
        body = {
            "model": self.model,
            "messages": messages,
            "temperature": temperature,
            "max_tokens": max_tokens,
        }
        token_reset = False
        for attempt in range(self.max_retries):
            if self.token is None or time.time() > self.expires_at - 60:
                self.refresh_token()
            headers = {
                "Authorization": f"Bearer {self.token}",
                "Content-Type": "application/json",
                "Accept": "application/json",
            }
            try:
                resp = self.session.post(
                    f"{self.base_url}/chat/completions", headers=headers, json=body, timeout=self.timeout
                )
            except requests.RequestException:
                self.backoff(attempt)
                continue
            if resp.status_code == 401 and not token_reset:
                self.token = None
                token_reset = True
                continue
            if resp.status_code in RETRY_STATUSES:
                self.backoff(attempt)
                continue
            if resp.status_code != 200:
                raise GigaChatError(f"Ошибка запроса {resp.status_code}: {resp.text[:200]}")
            time.sleep(self.pause)
            return resp.json()["choices"][0]["message"]["content"]
        raise GigaChatError("Исчерпаны попытки обращения к GigaChat")

    def ask_json_list(self, prompt, **kwargs):
        return extract_json_list(self.chat(prompt, **kwargs))
