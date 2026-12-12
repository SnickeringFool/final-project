pipeline {
    agent any
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Build JAR') {
            steps {
                sh 'sh ./mvnw -B clean package'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }
        stage('Push to Nexus') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'nexus-credentials',
                        usernameVariable: 'NEXUS_USER',
                        passwordVariable: 'NEXUS_PASSWORD')]) {
                    sh 'sh ./mvnw -B deploy -DskipTests -s ci-settings.xml -DaltDeploymentRepository=nexus::http://nexus:8081/repository/maven-snapshots/'
                }
            }
        }
    }
}
