*** Settings ***
Documentation    KONE Elevator Automation Demo

*** Variables ***
${CURRENT_FLOOR}    1
${MAX_FLOOR}        10

*** Test Cases ***
Verify Floor Selection
    ${requested_floor}=    Set Variable    5
    Should Be True    ${requested_floor} <= ${MAX_FLOOR}

Verify Elevator Door
    ${door_status}=    Set Variable    OPEN
    Should Be Equal    ${door_status}    OPEN

Verify Emergency Stop
    ${emergency}=    Set Variable    STOPPED
    Should Be Equal    ${emergency}    STOPPED

Verify Invalid Floor
    ${requested_floor}=    Set Variable    15
    Should Be True    ${requested_floor} > ${MAX_FLOOR}
