"""A tiny app for the Phase 4 "exits right away" drill. It needs DATABASE_NAME
to be set, and reads HOST/PORT to decide where to listen."""

import os
import sys

import uvicorn
from fastapi import FastAPI

if "DATABASE_NAME" not in os.environ:
    print("FATAL: DATABASE_NAME is not set", file=sys.stderr)
    sys.exit(1)

app = FastAPI()


@app.get("/")
def root():
    return {"db": os.environ["DATABASE_NAME"]}


if __name__ == "__main__":
    uvicorn.run(app, host=os.getenv("HOST", "0.0.0.0"), port=int(os.getenv("PORT", "8000")))  # noqa: S104
