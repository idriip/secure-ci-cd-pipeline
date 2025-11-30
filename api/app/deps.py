from pymongo import MongoClient

def get_db():
    client = MongoClient("mongodb://secure_user:secure_pass@mongo:27017")
    return client.securedb
