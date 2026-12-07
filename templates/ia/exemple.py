"""Pose une question au modèle local servi par `ollama serve`."""

import ollama

MODELE = "llama3.2:3b"

reponse = ollama.chat(
    model=MODELE,
    messages=[{"role": "user", "content": "Explique Nix en une phrase."}],
)
print(reponse.message.content)
