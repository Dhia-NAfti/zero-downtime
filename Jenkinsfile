pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        IMAGE_NAME = 'fulfillment-api'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Unit tests') {
            steps {
                sh '''
                    set -eu
                    python3 -m venv .venv-ci
                    . .venv-ci/bin/activate
                    python -m pip install --disable-pip-version-check -r requirements-dev.txt
                    python -m pytest -q
                '''
            }
        }

        stage('Secret scan - Gitleaks') {
            steps {
                sh 'gitleaks git --redact --exit-code 1 .'
            }
        }

        stage('Source scan - Semgrep') {
            steps {
                sh 'semgrep scan --config auto --error --jobs 1 .'
            }
        }

        stage('Dependency scan - pip-audit') {
            steps {
                sh 'pip-audit -r requirements.txt'
            }
        }

        stage('Filesystem scan - Trivy') {
            steps {
                sh '''
                    trivy fs \
                      --scanners vuln,misconfig,secret \
                      --exit-code 1 \
                      --severity HIGH,CRITICAL \
                      --skip-dirs .venv-ci \
                      --skip-dirs .git \
                      .
                '''
            }
        }

        stage('Build container') {
            steps {
                script {
                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()
                }

                sh 'docker build --pull --build-arg APP_VERSION=$IMAGE_TAG --tag $IMAGE_NAME:$IMAGE_TAG .'
            }
        }

        stage('Scan container - Trivy') {
            steps {
                sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL $IMAGE_NAME:$IMAGE_TAG'
            }
        }
    }

    post {
        always {
            sh '''
                if [ -n "${IMAGE_TAG:-}" ]; then
                    docker image rm -f "${IMAGE_NAME}:${IMAGE_TAG}" >/dev/null 2>&1 || true
                fi
            '''
        }
    }
}
