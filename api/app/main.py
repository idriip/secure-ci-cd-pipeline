from fastapi import FastAPI, Depends
from pymongo import MongoClient
from .deps import get_db

app = FastAPI(title="Secure DevSecOps API")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/secure-data")
def secure_data(db=Depends(get_db)):
    return {"message": "Secure data accessed", "db_status": str(db.list_collection_names())}
