
*** Settings ***
Documentation    KONE Elevator Functional Automation
Library    elevator.Elevator

*** Test Cases ***
Test Elevator Moves Up
    ${status}=    Select Floor    5
    Should Be Equal    ${status}    ACCEPTED
    ${result}=    Move Elevator
    Should Be Equal    ${result}    ARRIVED UP
    ${floor}=    Get Current Floor
    Should Be Equal As Integers    ${floor}    5

Test Elevator Moves Up And Down
    Select Floor    5
    Move Elevator
    Select Floor    2
    ${result}=    Move Elevator
    Should Be Equal    ${result}    ARRIVED DOWN
    ${floor}=    Get Current Floor
    Should Be Equal As Integers    ${floor}    2

Test Invalid Floor Selection
    ${result}=    Select Floor    15
    Should Be Equal    ${result}    INVALID FLOOR

Test Door Safety Interlock
    Select Floor    3
    Open Door
    ${result}=    Move Elevator
    Should Be Equal    ${result}    ERROR: DOOR IS OPEN

Test Emergency Stop
    Select Floor    5
    ${status}=    Emergency Stop
    Should Be Equal    ${status}    STOPPED
    ${result}=    Move Elevator
    Should Be Equal    ${result}    STOPPED
    ${floor}=    Get Current Floor
    Should Be Equal As Integers    ${floor}    1
