
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from elevator import Elevator

app = FastAPI(
    title="KONE Elevator Automation API",
    description="REST API for elevator functional testing",
    version="1.0.0"
)

# One shared elevator instance for this API application
elevator = Elevator()


class FloorRequest(BaseModel):
    floor: int


@app.get("/")
def home():
    return {"message": "Elevator API is running"}


@app.get("/status")
def get_status():
    return {
        "current_floor": elevator.current_floor,
        "max_floor": elevator.max_floor,
        "destination_floor": elevator.destination_floor,
        "door_status": elevator.door_status,
        "emergency_stopped": elevator.emergency_stopped
    }


@app.post("/select-floor")
def select_floor(request: FloorRequest):
    result = elevator.select_floor(request.floor)

    if result == "INVALID FLOOR":
        raise HTTPException(status_code=400, detail=result)

    if result == "STOPPED":
        raise HTTPException(status_code=409, detail=result)

    return {"result": result, "selected_floor": request.floor}


@app.post("/move")
def move_elevator():
    result = elevator.move_elevator()

    if result in ["STOPPED", "ERROR: DOOR IS OPEN", "NO DESTINATION"]:
        raise HTTPException(status_code=409, detail=result)

    return {
        "result": result,
        "current_floor": elevator.current_floor
    }


@app.post("/door/open")
def open_door():
    result = elevator.open_door()

    if result == "STOPPED":
        raise HTTPException(status_code=409, detail=result)

    return {"result": result}


@app.post("/door/close")
def close_door():
    result = elevator.close_door()
    return {"result": result}


@app.post("/emergency-stop")
def emergency_stop():
    result = elevator.emergency_stop()
    return {"result": result}


@app.post("/reset")
def reset_elevator():
    result = elevator.reset()
    return {"result": result}
