pipeline {
    agent any

    options {
        timestamps()
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Setup Python Environment') {
            steps {
                sh '''
                    python3 -m venv .venv
                    .venv/bin/python -m pip install --upgrade pip
                    .venv/bin/pip install -r requirements.txt
                '''
            }
        }

        stage('Run Robot Framework Tests') {
            steps {
                sh '''
                    mkdir -p results

                    nohup .venv/bin/python -m uvicorn main:app \
                        --host 127.0.0.1 --port 8000 \
                        > uvicorn.log 2>&1 &

                    SERVER_PID=$!
                    trap 'kill $SERVER_PID 2>/dev/null || true' EXIT

                    READY=0

                    for i in $(seq 1 30); do
                        if .venv/bin/python -c \
                            "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/status', timeout=2)" \
                            >/dev/null 2>&1; then
                            READY=1
                            break
                        fi
                        sleep 2
                    done

                    if [ "$READY" -ne 1 ]; then
                        echo "FastAPI server failed to start"
                        cat uvicorn.log
                        exit 1
                    fi

                    .venv/bin/robot \
                        --outputdir results \
                        --xunit results/robot-xunit.xml \
                        elevator_automation.robot elevator_api.robot
                '''
            }
        }
    }

    post {
        always {
            junit testResults: 'results/robot-xunit.xml',
                  allowEmptyResults: true

            archiveArtifacts artifacts: 'results/**,uvicorn.log',
                             allowEmptyArchive: true
        }
    }
}
