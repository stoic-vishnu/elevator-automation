class Elevator:

    ROBOT_LIBRARY_SCOPE = "TEST"

    def __init__(self):
        self.current_floor = 1
        self.max_floor = 10
        self.destination_floor = None
        self.door_status = "CLOSED"
        self.emergency_stopped = False

    def select_floor(self, floor):
    	floor = int(floor)

    	if floor < 1 or floor > self.max_floor:
        	return "INVALID FLOOR"

    	if self.emergency_stopped:
        	return "STOPPED"

    	self.destination_floor = floor
    	return "ACCEPTED"

    def open_door(self):
        if self.emergency_stopped:
            return "STOPPED"

        self.door_status = "OPEN"
        return "OPENED"

    def close_door(self):
        self.door_status = "CLOSED"
        return "CLOSED"

    def move_elevator(self):
        if self.emergency_stopped:
            return "STOPPED"

        if self.door_status == "OPEN":
            return "ERROR: DOOR IS OPEN"

        if self.destination_floor is None:
            return "NO DESTINATION"

        if self.destination_floor > self.current_floor:
            direction = "UP"
        elif self.destination_floor < self.current_floor:
            direction = "DOWN"
        else:
            return "ALREADY AT FLOOR"

        self.current_floor = self.destination_floor
        self.destination_floor = None

        return "ARRIVED " + direction

    def emergency_stop(self):
        self.emergency_stopped = True
        self.destination_floor = None
        return "STOPPED"

    def get_current_floor(self):
        return self.current_floor

    def reset(self):
        self.current_floor = 1
        self.destination_floor = None
        self.door_status = "CLOSED"
        self.emergency_stopped = False
        return "RESET SUCCESSFUL"
