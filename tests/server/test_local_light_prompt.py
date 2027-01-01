"""The short prompt for the local model keeps the user's notes and drops tool rules."""

from ultron.server import assistant_tools
from ultron.server import ultron_brain as brain


def _messages():
    return [
        {"role": "system", "content": brain._guard_prompt()},
        {"role": "user", "content": "hola"},
        {"role": "system", "content": "The user's request now: hola"},
    ]


def test_short_prompt_keeps_remembered_facts(monkeypatch):
    monkeypatch.delenv("ULTRON_LOCAL_LIGHT", raising=False)
    monkeypatch.setattr(assistant_tools, "memory_facts", lambda: ["likes tea"])
    out = brain._lighten(_messages())
    assert [m["role"] for m in out] == ["system", "user"]
    assert "likes tea" in out[0]["content"]
    assert len(out[0]["content"]) < len(brain._guard_prompt())


def test_short_prompt_can_be_turned_off(monkeypatch):
    monkeypatch.setenv("ULTRON_LOCAL_LIGHT", "0")
    messages = _messages()
    assert brain._lighten(messages) == messages


def test_offline_remember_saves_the_note():
    said = [{"role": "user", "content": "recuerda este numero: 84"}]
    assert brain._local_note(said) == "Anotado: este numero: 84."
    assert "este numero: 84" in assistant_tools.memory_facts()


def test_questions_are_not_saved():
    for text in ("recuerdas mi numero?", "remember when we met?", "what time is it"):
        assert brain._local_note([{"role": "user", "content": text}]) == ""
