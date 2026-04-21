def tagAndPush(String localImage, String repo, String registry, String credential) {
    docker.withRegistry(registry, credential) {
        sh "docker tag ${localImage} ${repo}:latest"
        sh "docker tag ${localImage} ${repo}:${env.BUILD_NUMBER}"
        sh "docker tag ${localImage} ${repo}:${env.APP_SEMANTIC_VERSION}"
        sh "docker push ${repo}:latest"
        sh "docker push ${repo}:${env.BUILD_NUMBER}"
        sh "docker push ${repo}:${env.APP_SEMANTIC_VERSION}"
    }
}

pipeline {
    agent any
    
    environment {
        IMAGE_NAME = "curso-devops-lab3"
        // CAMBIA estos repos por tus usuarios
        DH_REPO    = "gon.galdames/curso-devops-lab3"
        GHCR_REPO  = "ghcr.io/gon.galdames-ctrl/curso-devops-lab3"
        K8S_NAMESPACE  = "ggaldames"
        K8S_DEPLOYMENT = "curso-devops-deployment"
        K8S_CONTAINER  = "contenedor-curso-devops"
    }
    
    stages {
        stage("Integracion continua") {
            agent {
                docker {
                    image "node:24"
                    reuseNode true
                }
            }
            stages {
                stage("CI - version") {
                    steps {
                        script {
                            env.APP_SEMANTIC_VERSION = sh(
                                script: 'npm pkg get version | tr -d \'"\'',
                                returnStdout: true
                            ).trim()
                            echo "Version semantica detectada: ${env.APP_SEMANTIC_VERSION}"
                        }
                    }
                }
                stage("CI - dependencias") {
                    steps {
                        sh "npm install"
                    }
                }
                stage("CI - lint") {
                    steps {
                        sh "npm run lint"
                    }
                }
                stage("CI - test con cobertura") {
                    steps {
                        sh "npm run test:cov"
                    }
                }
                stage("CI - build") {
                    steps {
                        sh "npm run build"
                    }
                }
            }
        }
        
//        stage("Quality Assurance") {
//            agent {
//                docker {
//                    image 'sonarsource/sonar-scanner-cli'
//                    args '--network=devops-infra_default'
//                    reuseNode true
//                }
//            }
//            stages {
//                stage("SonarQube analysis") {
//                    steps {
//                        withSonarQubeEnv('sonarqube') {
//                            sh 'sonar-scanner'
//                        }
//                    }
//                }
//                stage("Quality Gate validation") {
//                    steps {
//                        script {
//                            def qualityGate = waitForQualityGate()
//                            if(qualityGate.status != 'OK') {
//                                error "La puerta de calidad ha fallado: ${qualityGate.status}"
//                            }
//                        }
//                    }
//                }
//           }
//        }
        
        stage("CD - Build Docker image") {
            steps {
                sh "docker build -t ${env.IMAGE_NAME} ."
                script {
                    if (!env.APP_SEMANTIC_VERSION?.trim()) {
                        error("APP_SEMANTIC_VERSION no definida")
                    }
                    tagAndPush(env.IMAGE_NAME, env.DH_REPO, "https://index.docker.io/v1/", "credencial-dh")
                    tagAndPush(env.IMAGE_NAME, env.GHCR_REPO, "https://ghcr.io", "credencial-gh")
                }
            }
        }
        
        stage("CD - Despliegue en Kubernetes") {
            agent {
                docker {
                    image 'alpine/k8s:1.34.6'
                    reuseNode true
                }
            }
            steps {
                script {
                    if (!env.BUILD_NUMBER?.trim()) {
                        error("BUILD_NUMBER no definida para el despliegue")
                    }
                }
                withKubeConfig([credentialsId: 'credencial-k8']) {
                    sh """
                        kubectl set image deployment/${env.K8S_DEPLOYMENT} ${env.K8S_CONTAINER}=${env.DH_REPO}:${env.BUILD_NUMBER} -n ${env.K8S_NAMESPACE}
                        kubectl rollout status deployment/${env.K8S_DEPLOYMENT} -n ${env.K8S_NAMESPACE}
                    """
                }
            }
        }
    }
}
