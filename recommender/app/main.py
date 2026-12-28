"""Meal-recommendation service. Internal: only Laravel calls it."""

from fastapi import FastAPI

app = FastAPI(title="Child Health Recommender")


@app.get("/")
def root() -> dict[str, str]:
    return {"service": "recommender"}
