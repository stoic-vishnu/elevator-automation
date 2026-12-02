
*** Settings ***
Documentation    KONE Elevator REST API Automation
Library          RequestsLibrary
Library          Collections

Suite Setup      Create Session    elevator    ${BASE_URL}
Test Setup       Reset Elevator State

*** Variables ***
${BASE_URL}      http://127.0.0.1:8000

*** Test Cases ***
Test Elevator API Status
    ${response}=    GET On Session    elevator    /status
    Should Be Equal As Integers    ${response.status_code}    200
    ${data}=    Evaluate    $response.json()
    Should Be Equal As Integers    ${data}[current_floor]    1
    Should Be Equal    ${data}[door_status]    CLOSED

Test Elevator Moves Up Through API
    &{payload}=    Create Dictionary    floor=5
    ${select}=    POST On Session    elevator    /select-floor    json=${payload}
    Should Be Equal As Integers    ${select.status_code}    200

    ${move}=    POST On Session    elevator    /move
    Should Be Equal As Integers    ${move.status_code}    200
    ${data}=    Evaluate    $move.json()
    Should Be Equal    ${data}[result]    ARRIVED UP
    Should Be Equal As Integers    ${data}[current_floor]    5

Test Elevator Moves Down Through API
    &{up}=    Create Dictionary    floor=5
    POST On Session    elevator    /select-floor    json=${up}
    POST On Session    elevator    /move

    &{down}=    Create Dictionary    floor=2
    POST On Session    elevator    /select-floor    json=${down}
    ${move}=    POST On Session    elevator    /move
    ${data}=    Evaluate    $move.json()
    Should Be Equal    ${data}[result]    ARRIVED DOWN
    Should Be Equal As Integers    ${data}[current_floor]    2

Test Invalid Floor API
    &{payload}=    Create Dictionary    floor=15
    ${response}=    POST On Session    elevator    /select-floor
    ...    json=${payload}    expected_status=400
    ${data}=    Evaluate    $response.json()
    Should Be Equal    ${data}[detail]    INVALID FLOOR

Test Elevator Door Safety API
    POST On Session    elevator    /door/open
    ${response}=    POST On Session    elevator    /move
    ...    expected_status=409
    ${data}=    Evaluate    $response.json()
    Should Be Equal    ${data}[detail]    ERROR: DOOR IS OPEN

Test Elevator Door Close API
    POST On Session    elevator    /door/open
    ${response}=    POST On Session    elevator    /door/close
    Should Be Equal As Integers    ${response.status_code}    200
    ${data}=    Evaluate    $response.json()
    Should Be Equal    ${data}[result]    CLOSED

Test Emergency Stop API
    &{payload}=    Create Dictionary    floor=5
    POST On Session    elevator    /select-floor    json=${payload}

    ${stop}=    POST On Session    elevator    /emergency-stop
    Should Be Equal As Integers    ${stop.status_code}    200

    ${move}=    POST On Session    elevator    /move
    ...    expected_status=409
    ${data}=    Evaluate    $move.json()
    Should Be Equal    ${data}[detail]    STOPPED

*** Keywords ***
Reset Elevator State
    ${response}=    POST On Session    elevator    /reset
    Should Be Equal As Integers    ${response.status_code}    200
