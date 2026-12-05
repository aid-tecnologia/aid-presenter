#!/usr/bin/env python3
"""E2E Wi-Fi local — HOST/DISPLAY em dois dispositivos reais.

Automatiza o fluxo validado manualmente em 2026-12-04:

  HOST (celular)                  DISPLAY (tablet)
  ---------------                 -----------------
  Dispositivos → Wi-Fi local       Dispositivos → Wi-Fi local
  → Criar sessão (HOST)           → Entrar como DISPLAY
  extrai qrPayload                → preenche URL/sessão/token/código
                                  → Conectar manualmente
  Iniciar apresentação  ────────►  sincroniza o slide
  Próximo / Anterior    ────────►  slide X de Y
  Pausar / Retomar      ────────►  overlay de pausa
  Encerrar              ────────►  "Apresentação encerrada"

O script localiza elementos pela árvore do `uiautomator` (texto/descrição e
`bounds`), então não depende de resolução ou de coordenadas fixas. Cada
execução extrai um `qrPayload` novo — nada de sessão/token é versionado.

Uso:
    # roda contra os apps já instalados
    python3 mobile/tool/e2e_wifi.py

    # compila e instala o debug APK antes de rodar
    python3 mobile/tool/e2e_wifi.py --build --install

    # dispositivos diferentes (ou via env HOST_SERIAL/DISPLAY_SERIAL)
    python3 mobile/tool/e2e_wifi.py \\
        --host-serial 0047002629 --display-serial 080221190336793

    # ver todas as opções
    python3 mobile/tool/e2e_wifi.py --help

Requisitos: `adb` no PATH, os dois aparelhos em `adb devices`, mesma rede
Wi-Fi local (sem internet/Relay) e o debug APK instalado (ou `--build`).
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime
from xml.etree import ElementTree as ET

PACKAGE = "com.aidtecnologia.aid_presenter"
ACTIVITY = f"{PACKAGE}/.MainActivity"
DEFAULT_HOST = "0047002629"
DEFAULT_DISPLAY = "080221190336793"

BOUNDS_RE = re.compile(r"\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]")
SLIDE_RE = re.compile(r"^Slide\s+(\d+)\s+de\s+(\d+)$")
# O contador do HOST vem combinado com o nome do slide no content-desc
# ("2 / 3\nsample.pdf\nPágina 2 de 3"), então buscamos como substring.
COUNTER_RE = re.compile(r"(?<![\d/])(\d+)\s*/\s*(\d+)(?![\d/])")


class E2EError(RuntimeError):
    """Falha de asserção do fluxo E2E."""


def log(message: str) -> None:
    stamp = datetime.now().strftime("%H:%M:%S")
    print(f"[{stamp}] {message}", flush=True)


def run(cmd: list[str], *, timeout: float = 60, check: bool = True) -> subprocess.CompletedProcess:
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    if check and result.returncode != 0:
        raise E2EError(
            f"comando falhou ({result.returncode}): {' '.join(cmd)}\n"
            f"stdout: {result.stdout.strip()}\nstderr: {result.stderr.strip()}"
        )
    return result


def parse_bounds(value: str) -> tuple[int, int, int, int] | None:
    match = BOUNDS_RE.search(value or "")
    if not match:
        return None
    return tuple(int(part) for part in match.groups())  # type: ignore[return-value]


def center(bounds: tuple[int, int, int, int]) -> tuple[int, int]:
    x1, y1, x2, y2 = bounds
    return (x1 + x2) // 2, (y1 + y2) // 2


class Node:
    """Um nó da árvore do uiautomator, já normalizado."""

    def __init__(self, raw: ET.Element):
        self.text = raw.get("text") or ""
        self.desc = raw.get("content-desc") or ""
        self.cls = raw.get("class") or ""
        self.bounds = parse_bounds(raw.get("bounds") or "")
        self.enabled = (raw.get("enabled") or "true") == "true"

    @property
    def label(self) -> str:
        return self.text or self.desc

    def __repr__(self) -> str:  # pragma: no cover - só diagnóstico
        return f"Node({self.label!r}, {self.bounds}, {self.cls})"


class Device:
    def __init__(self, serial: str, role: str):
        self.serial = serial
        self.role = role

    def adb(self, *args: str, timeout: float = 60) -> subprocess.CompletedProcess:
        return run(["adb", "-s", self.serial, *args], timeout=timeout)

    def shell(self, *args: str, timeout: float = 60) -> subprocess.CompletedProcess:
        return self.adb("shell", *args, timeout=timeout)

    def exec_out(self, *args: str, timeout: float = 60) -> bytes:
        result = subprocess.run(
            ["adb", "-s", self.serial, "exec-out", *args],
            capture_output=True,
            timeout=timeout,
        )
        if result.returncode != 0:
            raise E2EError(
                f"[{self.role}] exec-out falhou: {' '.join(args)}: "
                f"{result.stderr.decode(errors='replace').strip()}"
            )
        return result.stdout

    # --- dispositivo ---------------------------------------------------

    def ensure_online(self, timeout: float = 20) -> None:
        log(f"[{self.role}] aguardando {self.serial} em adb devices…")
        deadline = time.time() + timeout
        while time.time() < deadline:
            result = run(["adb", "devices"], check=False)
            for line in result.stdout.splitlines():
                if line.startswith(self.serial) and line.rstrip().endswith("device"):
                    log(f"[{self.role}] {self.serial} online")
                    return
            time.sleep(1)
        raise E2EError(f"[{self.role}] dispositivo {self.serial} não está online")

    def start_app(self) -> None:
        log(f"[{self.role}] reiniciando {PACKAGE}…")
        self.shell("am", "force-stop", PACKAGE)
        time.sleep(1)
        self.shell("am", "start", "-n", ACTIVITY)
        # A home do app tem o botão "Conectar dispositivo"; garante que carregou.
        self.wait_for(
            lambda nodes: find(nodes, text="Conectar dispositivo", cls="Button"),
            "'Conectar dispositivo' (home)",
            timeout=30,
        )
        # Tablets mais lentos podem expor a semântica antes de a árvore de
        # gestos estar pronta; uma pequena folga evita o primeiro toque perdido.
        time.sleep(1.5)

    def stop_app(self) -> None:
        self.shell("am", "force-stop", PACKAGE, timeout=20)

    # --- uiautomator ---------------------------------------------------

    def dump(self) -> list[Node]:
        last_error = "sem detalhes"
        deadline = time.time() + 20
        while time.time() < deadline:
            try:
                result = self.shell(
                    "uiautomator", "dump", "/sdcard/e2e_ui.xml", timeout=25
                )
            except subprocess.TimeoutExpired:
                last_error = "uiautomator dump expirou"
                continue
            if "dumped to" not in result.stdout.lower():
                last_error = (
                    result.stdout.strip() or result.stderr.strip() or "dump não confirmado"
                )
                time.sleep(0.4)
                continue

            # O serviço pode ainda estar gravando o arquivo: só aceita quando o
            # documento estiver completo. Não apagamos antes para não ler um
            # dump parcial (apenas o prólogo XML).
            for _ in range(20):
                try:
                    payload = self.exec_out("cat", "/sdcard/e2e_ui.xml", timeout=25)
                except (E2EError, subprocess.TimeoutExpired) as error:
                    last_error = str(error)
                    time.sleep(0.2)
                    continue
                if b"</hierarchy>" not in payload:
                    last_error = "dump parcial (ainda gravando)"
                    time.sleep(0.2)
                    continue
                try:
                    root = ET.fromstring(payload)
                except ET.ParseError as error:
                    last_error = str(error)
                    time.sleep(0.2)
                    continue
                return [Node(node) for node in root.iter("node")]
        raise E2EError(f"[{self.role}] não foi possível ler a UI ({last_error})")

    def wait_for(self, predicate, description: str, timeout: float = 30) -> Node:
        deadline = time.time() + timeout
        while time.time() < deadline:
            try:
                nodes = self.dump()
            except E2EError:
                # UI instável/animando; tenta de novo até o timeout.
                time.sleep(0.5)
                continue
            node = predicate(nodes)
            if node is not None:
                return node
            time.sleep(0.5)
        raise E2EError(
            f"[{self.role}] timeout ({timeout:.0f}s) aguardando {description}"
        )

    def wait_absent(self, predicate, description: str, timeout: float = 15) -> None:
        deadline = time.time() + timeout
        while time.time() < deadline:
            try:
                nodes = self.dump()
            except E2EError:
                time.sleep(0.5)
                continue
            if predicate(nodes) is None:
                return
            time.sleep(0.5)
        raise E2EError(
            f"[{self.role}] {description} continuou visível após {timeout:.0f}s"
        )

    # --- ações ---------------------------------------------------------

    def tap(self, node: Node) -> None:
        if node.bounds is None:
            raise E2EError(f"[{self.role}] nó sem bounds: {node!r}")
        x, y = center(node.bounds)
        self.shell("input", "tap", str(x), str(y))
        time.sleep(0.4)

    def tap_text(
        self,
        text: str,
        *,
        cls: str | None = None,
        contains: bool = False,
        timeout: float = 20,
    ) -> Node:
        node = self.wait_for(
            lambda nodes: find(nodes, text=text, cls=cls, contains=contains),
            f"'{text}'",
            timeout=timeout,
        )
        self.tap(node)
        return node

    def type_into(self, node: Node, value: str) -> None:
        self.tap(node)
        time.sleep(0.3)
        # Os valores usados aqui (URL, sessão, token, código) não têm espaços
        # nem aspas, então `input text` funciona direto.
        self.shell("input", "text", value)
        # Esconde o teclado; sem isso o layout rola e os campos seguintes mudam
        # de posição. BACK com o IME aberto apenas fecha o teclado.
        self.shell("input", "keyevent", "KEYCODE_BACK")
        time.sleep(0.4)

    def screenshot(self, path: str) -> None:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        data = self.exec_out("screencap", "-p", timeout=30)
        with open(path, "wb") as handle:
            handle.write(data)

    def save_ui(self, path: str) -> None:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        try:
            payload = self.exec_out("cat", "/sdcard/e2e_ui.xml", timeout=20)
        except E2EError:
            self.dump()
            payload = self.exec_out("cat", "/sdcard/e2e_ui.xml", timeout=20)
        with open(path, "wb") as handle:
            handle.write(payload)

    def pid(self) -> str | None:
        result = self.shell("pidof", PACKAGE, timeout=15)
        value = result.stdout.strip()
        return value.split()[0] if value else None

    def dump_logcat(self, path: str) -> None:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        pid = self.pid()
        args = ["-d"]
        if pid:
            args += ["--pid", pid]
        result = self.shell("logcat", *args, timeout=60)
        with open(path, "w", encoding="utf-8", errors="replace") as handle:
            handle.write(f"# serial={self.serial} pid={pid}\n")
            handle.write(result.stdout)


# --- busca na árvore ---------------------------------------------------


def _matches(node: Node, text: str | None, cls: str | None, contains: bool) -> bool:
    if text is not None:
        label = node.label
        if (text not in label) if contains else (label != text):
            return False
    if cls is not None and cls not in node.cls:
        return False
    return True


def find(
    nodes: list[Node],
    *,
    text: str | None = None,
    cls: str | None = None,
    contains: bool = False,
) -> Node | None:
    for node in nodes:
        if _matches(node, text, cls, contains):
            return node
    return None


def find_all(
    nodes: list[Node],
    *,
    text: str | None = None,
    cls: str | None = None,
    contains: bool = False,
) -> list[Node]:
    return [node for node in nodes if _matches(node, text, cls, contains)]


def by_y(node: Node) -> int:
    return node.bounds[1] if node.bounds else 0


# --- navegação ---------------------------------------------------------


def ensure_screen(
    device: Device,
    target,
    description: str,
    *,
    trigger: tuple[str, str | None, bool] | None = None,
    attempts: int = 3,
    per_try: float = 12,
) -> None:
    """Garante que a tela `target` está visível, repetindo o toque se preciso.

    Um toque pode ser perdido durante transições do Flutter; em vez de falhar de
    imediato, confere a tela e tenta de novo. `trigger` é (texto, classe, contains).
    """
    for attempt in range(1, attempts + 1):
        try:
            if target(device.dump()) is not None:
                return
        except E2EError:
            pass
        if trigger is not None:
            text, cls, contains = trigger
            try:
                device.tap_text(text, cls=cls, contains=contains, timeout=8)
            except E2EError:
                pass
        try:
            device.wait_for(target, description, timeout=per_try)
            return
        except E2EError:
            log(
                f"[{device.role}] tentativa {attempt}/{attempts} não chegou em "
                f"{description}; repetindo"
            )
    raise E2EError(
        f"[{device.role}] não foi possível chegar em {description} "
        f"após {attempts} tentativas"
    )


def open_wifi_role(device: Device, role: str) -> None:
    """Home → Dispositivos → Wi-Fi local → papel escolhido."""
    # Home → Dispositivos. O ListTile "Wi-Fi local" junta título + subtítulo no
    # rótulo ("Wi-Fi local\nCelular..."), então usamos substring e classe Button.
    ensure_screen(
        device,
        lambda nodes: find(nodes, text="Wi-Fi local", cls="Button", contains=True),
        "tela de Dispositivos",
        trigger=("Conectar dispositivo", "Button", False),
    )
    # Dispositivos → papel (abre a bottom sheet).
    role_label = "Criar sessão (HOST)" if role == "host" else "Entrar como DISPLAY"
    ensure_screen(
        device,
        lambda nodes: find(nodes, text=role_label, cls="Button", contains=True),
        f"opção '{role_label}'",
        trigger=("Wi-Fi local", "Button", True),
    )
    # Papel → próxima tela. O alvo é a *próxima* tela (não o botão do papel),
    # senão ensure_screen acharia que já chegou só porque o botão está visível.
    if role == "host":
        ensure_screen(
            device,
            lambda nodes: find(nodes, text="Iniciar apresentação", cls="Button"),
            "tela de sessão do HOST",
            trigger=(role_label, "Button", True),
            per_try=15,
        )
    else:
        ensure_screen(
            device,
            lambda nodes: find(nodes, text="Conectar manualmente", cls="Button"),
            "tela de conexão do DISPLAY",
            trigger=(role_label, "Button", True),
            per_try=15,
        )


def navigate_host(host: Device) -> dict:
    log("[HOST] Dispositivos → Wi-Fi local → Criar sessão (HOST)")
    open_wifi_role(host, "host")
    host.wait_for(
        lambda nodes: find(nodes, text="Iniciar apresentação", cls="Button"),
        "'Iniciar apresentação'",
        timeout=40,
    )

    def payload_node(nodes: list[Node]) -> Node | None:
        candidates = [
            node
            for node in nodes
            if '"url"' in (node.text + node.desc) and '"token"' in (node.text + node.desc)
        ]
        return max(candidates, key=lambda n: len(n.text + n.desc), default=None)

    node = host.wait_for(payload_node, "qrPayload do HOST", timeout=40)
    payload = node.text if '"url"' in node.text else node.desc
    log(f"[HOST] qrPayload recebido ({len(payload)} chars)")
    try:
        data = json.loads(payload)
    except json.JSONDecodeError as error:
        raise E2EError(f"[HOST] qrPayload inválido: {error}: {payload!r}") from error
    for key in ("url", "sessionId", "token"):
        if not data.get(key):
            raise E2EError(f"[HOST] qrPayload sem '{key}': {payload!r}")
    return data


def connect_display(display: Device, pairing: dict) -> None:
    log("[DISPLAY] Dispositivos → Wi-Fi local → Entrar como DISPLAY")
    open_wifi_role(display, "display")
    display.wait_for(
        lambda nodes: find(nodes, text="Conectar manualmente", cls="Button"),
        "'Conectar manualmente'",
        timeout=30,
    )

    # 5 EditTexts: [QR colado], [URL], [sessão], [token], [código].
    # Lê as posições antes de abrir o teclado; o BACK restaura o layout a cada
    # preenchimento, então as coordenadas continuam válidas.
    nodes = display.dump()
    edits = sorted(find_all(nodes, cls="EditText"), key=by_y)
    if len(edits) < 5:
        raise E2EError(
            f"[DISPLAY] esperava 5 campos EditText, encontrei {len(edits)}: "
            f"{edits}"
        )
    fields = edits[1:5]
    values = [pairing["url"], pairing["sessionId"], pairing["token"], pairing.get("code", "")]

    for node, value in zip(fields, values):
        display.type_into(node, value)

    # Confere o conteúdo dos campos antes de conectar.
    nodes = display.dump()
    edits = sorted(find_all(nodes, cls="EditText"), key=by_y)
    filled = [node.text for node in edits[1:5]]
    for label, expected, actual in zip(
        ("URL", "sessão", "token", "código"), values, filled
    ):
        if actual != expected:
            raise E2EError(
                f"[DISPLAY] campo {label} incorreto: esperado {expected!r}, "
                f"obtido {actual!r}"
            )
    log("[DISPLAY] campos preenchidos e conferidos")

    display.tap_text("Conectar manualmente", cls="Button")


# --- apresentação ------------------------------------------------------


def display_slide(display: Device, timeout: float = 60) -> tuple[int, int]:
    node = display.wait_for(
        _slide_node,
        "contador 'Slide X de Y'",
        timeout=timeout,
    )
    match = SLIDE_RE.match(node.desc) or SLIDE_RE.match(node.text)
    if not match:
        raise E2EError(f"[DISPLAY] contador inesperado: {node!r}")
    return int(match.group(1)), int(match.group(2))


def _slide_node(nodes: list[Node]) -> Node | None:
    """Retorna o nó cujo rótulo é 'Slide X de Y'."""
    for node in nodes:
        if SLIDE_RE.match(node.desc) or SLIDE_RE.match(node.text):
            return node
    return None


def host_counter(host: Device) -> tuple[int, int]:
    node = host.wait_for(
        lambda nodes: _counter_node(nodes),
        "contador 'N / M' no HOST",
        timeout=20,
    )
    match = COUNTER_RE.search(node.text or node.desc)
    if not match:
        raise E2EError(f"[HOST] contador inesperado: {node!r}")
    return int(match.group(1)), int(match.group(2))


def _counter_node(nodes: list[Node]) -> Node | None:
    for node in nodes:
        if COUNTER_RE.search(node.text) or COUNTER_RE.search(node.desc):
            return node
    return None


def expect_slide(display: Device, expected: int, total: int, step: str) -> None:
    def matching(nodes: list[Node]) -> Node | None:
        node = _slide_node(nodes)
        if node is not None and (
            node.desc.startswith(f"Slide {expected} de ")
            or node.text.startswith(f"Slide {expected} de ")
        ):
            return node
        return None

    node = display.wait_for(
        matching,
        f"DISPLAY em 'Slide {expected} de {total}' ({step})",
        timeout=30,
    )
    log(f"[DISPLAY] {node.desc or node.text} ({step})")


def run_presentation(host: Device, display: Device, out_dir: str) -> None:
    host.wait_for(
        lambda nodes: find(nodes, text="Tablet conectado", contains=True),
        "'Tablet conectado'",
        timeout=45,
    )
    log("[HOST] tablet conectado")
    host.screenshot(os.path.join(out_dir, "03_host_connected.png"))

    log("[HOST] Iniciar apresentação")
    host.tap_text("Iniciar apresentação", cls="Button", timeout=30)
    host.wait_for(
        lambda nodes: find(nodes, text="Controle da apresentação", contains=True),
        "tela de controle do HOST",
        timeout=45,
    )

    start, total = display_slide(display, timeout=90)
    log(f"[DISPLAY] apresentação sincronizada em 'Slide {start} de {total}'")
    host.screenshot(os.path.join(out_dir, "04_host_control.png"))
    display.screenshot(os.path.join(out_dir, "05_display_slide.png"))

    current, host_total = host_counter(host)
    if host_total != total:
        raise E2EError(
            f"[HOST] total {host_total} != DISPLAY total {total}"
        )
    if current != start:
        raise E2EError(
            f"[HOST] slide atual {current} != DISPLAY {start}"
        )

    # Escolhe a direção possível para exercitar Próximo e Anterior mesmo que a
    # apresentação retome de um slide do meio (lastSlideIndex persistido).
    if start < total:
        first, second = ("Próximo", start + 1), ("Anterior", start)
    else:
        first, second = ("Anterior", start - 1), ("Próximo", start)

    for button, expected in (first, second):
        log(f"[HOST] {button} → esperado Slide {expected}")
        host.tap_text(button, cls="Button", timeout=20)
        expect_slide(display, expected, total, button)
        if button == "Próximo":
            display.screenshot(os.path.join(out_dir, "06_display_next.png"))

    log("[HOST] Pausar")
    host.tap_text("Pausar", cls="Button", timeout=20)
    display.wait_for(
        lambda nodes: find(nodes, text="Apresentação pausada", contains=True),
        "overlay 'Apresentação pausada'",
        timeout=20,
    )
    host.wait_for(
        lambda nodes: find(nodes, text="Retomar", cls="Button"),
        "botão 'Retomar' no HOST",
        timeout=20,
    )
    display.screenshot(os.path.join(out_dir, "07_display_paused.png"))

    log("[HOST] Retomar")
    host.tap_text("Retomar", cls="Button", timeout=20)
    display.wait_absent(
        lambda node: find(node, text="Apresentação pausada", contains=True),
        "overlay 'Apresentação pausada'",
        timeout=20,
    )
    host.wait_for(
        lambda nodes: find(nodes, text="Pausar", cls="Button"),
        "botão 'Pausar' no HOST",
        timeout=20,
    )
    log("[DISPLAY] pausa removida")

    log("[HOST] Encerrar")
    host.tap_text("Encerrar", cls="Button", timeout=20)
    display.wait_for(
        lambda nodes: find(nodes, text="Apresentação encerrada", contains=True),
        "'Apresentação encerrada'",
        timeout=30,
    )
    display.screenshot(os.path.join(out_dir, "08_display_ended.png"))
    log("[DISPLAY] Apresentação encerrada")


# --- build / instalação ------------------------------------------------


def mobile_dir() -> str:
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def build_apk() -> str:
    path = os.path.join(mobile_dir(), "build", "app", "outputs", "flutter-apk", "app-debug.apk")
    log("compilando APK debug…")
    run(["flutter", "build", "apk", "--debug"], timeout=1800)
    if not os.path.exists(path):
        raise E2EError(f"APK não encontrado em {path}")
    return path


def install_apk(devices: list[Device], apk: str) -> None:
    for device in devices:
        log(f"[{device.role}] instalando {os.path.basename(apk)}…")
        run(["adb", "-s", device.serial, "install", "-r", apk], timeout=300)


# --- main --------------------------------------------------------------


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="E2E Wi-Fi local HOST/DISPLAY (adb + uiautomator).",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--host-serial",
        default=os.environ.get("HOST_SERIAL", DEFAULT_HOST),
        help=f"serial do HOST (default: {DEFAULT_HOST})",
    )
    parser.add_argument(
        "--display-serial",
        default=os.environ.get("DISPLAY_SERIAL", DEFAULT_DISPLAY),
        help=f"serial do DISPLAY (default: {DEFAULT_DISPLAY})",
    )
    parser.add_argument(
        "--build", action="store_true", help="compila o APK debug antes de rodar"
    )
    parser.add_argument(
        "--install",
        action="store_true",
        help="instala o APK debug (-r) nos dois aparelhos antes de rodar",
    )
    parser.add_argument(
        "--apk",
        default=None,
        help="caminho do APK para --install (default: build/app/outputs/flutter-apk/app-debug.apk)",
    )
    parser.add_argument(
        "--out",
        default=None,
        help="diretório de evidências (default: mobile/build/e2e_wifi/<timestamp>)",
    )
    args = parser.parse_args(argv)

    out_dir = args.out or os.path.join(
        mobile_dir(),
        "build",
        "e2e_wifi",
        datetime.now().strftime("%Y%m%d-%H%M%S"),
    )
    os.makedirs(out_dir, exist_ok=True)

    host = Device(args.host_serial, "HOST")
    display = Device(args.display_serial, "DISPLAY")
    devices = [host, display]

    log(f"evidências em {out_dir}")
    try:
        for device in devices:
            device.ensure_online()

        apk = args.apk
        if args.build:
            apk = build_apk()
        if args.install:
            apk = apk or os.path.join(
                mobile_dir(), "build", "app", "outputs", "flutter-apk", "app-debug.apk"
            )
            if not os.path.exists(apk):
                raise E2EError(
                    f"APK não encontrado: {apk}. Rode com --build para compilar."
                )
            install_apk(devices, apk)

        for device in devices:
            device.start_app()

        pairing = navigate_host(host)
        host.screenshot(os.path.join(out_dir, "01_host_session.png"))

        connect_display(display, pairing)
        display.wait_for(
            lambda nodes: find(nodes, text="Aguardando apresentação", contains=True)
            or _slide_node(nodes),
            "DISPLAY conectado",
            timeout=45,
        )
        display.screenshot(os.path.join(out_dir, "02_display_connected.png"))

        run_presentation(host, display, out_dir)

        for device in devices:
            device.dump_logcat(os.path.join(out_dir, f"{device.role.lower()}_logcat.txt"))

        # Falha explícita se houver erro do Flutter nos logs.
        problems = []
        for device in devices:
            path = os.path.join(out_dir, f"{device.role.lower()}_logcat.txt")
            with open(path, encoding="utf-8", errors="replace") as handle:
                for line in handle:
                    if "E/flutter" in line or "FATAL EXCEPTION" in line:
                        problems.append(f"[{device.role}] {line.rstrip()}")
        if problems:
            raise E2EError("erros nos logs:\n  " + "\n  ".join(problems))

        log("✅ E2E concluído com sucesso")
        log(f"evidências: {out_dir}")
        return 0
    except E2EError as error:
        log(f"❌ {error}")
        for device in devices:
            try:
                device.screenshot(
                    os.path.join(out_dir, f"failure_{device.role.lower()}.png")
                )
                device.save_ui(os.path.join(out_dir, f"failure_{device.role.lower()}.xml"))
            except Exception:  # noqa: BLE001 - diagnóstico best-effort
                pass
        log(f"estado salvo em {out_dir}")
        return 1


if __name__ == "__main__":
    sys.exit(main())
