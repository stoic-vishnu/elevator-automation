*** Settings ***
Documentation    My First KONE Automation Demo

*** Test Cases ***
Verify Addition
    ${result}=    Evaluate    10 + 20
    Should Be Equal As Integers    ${result}    30

Verify Python Environment
    Log    Python environment is working successfully

Verify Robot Framework
    Log    Robot Framework automation is running
