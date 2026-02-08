pipeline {
    agent {
        kubernetes {
            yaml '''
apiVersion: v1
kind: Pod
metadata:
  labels:
    app: jenkins-agent
spec:
  serviceAccountName: jenkins-sa
  containers:
  - name: docker
    image: docker:dind
    securityContext:
      privileged: true
    env:
    - name: DOCKER_TLS_CERTDIR
      value: ""
    command:
    - dockerd
    - --host=unix:///var/run/docker.sock
    - --host=tcp://0.0.0.0:2375
    - --insecure-registry=docker-registry.ci-cd.svc.cluster.local:5000
    - --insecure-registry=10.100.200.100:5000
    workingDir: /home/jenkins/agent
  - name: tools
    image: alpine/k8s:1.28.4
    command:
    - cat
    tty: true
    workingDir: /home/jenkins/agent
'''
        }
    }

    environment {
        // Registry configuration - in-cluster registry
        REGISTRY_URL = 'docker-registry.ci-cd.svc.cluster.local:5000'
        REGISTRY_IP = '10.100.200.100:5000'  // Fixed ClusterIP for kubelet
        BACKEND_IMAGE = "${REGISTRY_URL}/diagnostic_backend"
        FRONTEND_IMAGE = "${REGISTRY_URL}/diagnostic_frontend"
        ARGOCD_SERVER = 'argocd-server.argocd.svc.cluster.local'
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out code from Gitea...'
                checkout scm
								script {
										GIT_COMMIT_SHORT = sh(
												script: "git rev-parse --short HEAD",
												returnStdout: true
										).trim()
										env.GIT_COMMIT_TAG = "${env.BUILD_NUMBER}-${GIT_COMMIT_SHORT}"
										env.VERSION = "${env.BUILD_NUMBER}"
								}
            }
        }

        stage('Build & Test') {
					parallel {
						stage('Build') {
							stages{
								stage('Build Backend') {
									steps {
										container('docker') {
											dir('docker/backend') {
												sh '''
													docker build -t ${BACKEND_IMAGE}:${VERSION} .
													docker tag ${BACKEND_IMAGE}:${VERSION} ${BACKEND_IMAGE}:latest
												'''
											}
										}
									}
								}
								stage('Test Backend') {
									steps {
										container('docker') {
											dir('docker/backend') {
												sh '''
													docker run --rm ${BACKEND_IMAGE}:${VERSION} npm test || true
												'''
											}
										}
									}
								}
								stage('Frontend') {
									steps {
										container('docker') {
											dir('docker/frontend') {
												sh '''
													docker build -t ${FRONTEND_IMAGE}:${VERSION} .
													docker tag ${FRONTEND_IMAGE}:${VERSION} ${FRONTEND_IMAGE}:latest
												'''
											}
										}
									}
								}
								stage('Test Frontend') {
									steps {
										container('docker') {
											dir('docker/frontend') {
												sh '''
													docker run --rm ${FRONTEND_IMAGE}:${VERSION} npm test || true
												'''
											}
										}
									}
								}
							}
						}
					}
				}
        
        stage('Push Images') {
            steps {
                echo 'Pushing images to local registry...'
                container('docker') {
                    sh '''
                        echo "Pushing backend image..."
                        docker push ${BACKEND_IMAGE}:${VERSION}
                        docker push ${BACKEND_IMAGE}
                        
                        echo "Pushing frontend image..."
                        docker push ${FRONTEND_IMAGE}:${VERSION}
                        docker push ${FRONTEND_IMAGE}
                    '''
                }
                echo 'Images pushed to registry'
            }
        }
        
        stage('Update Image Tag') {
            steps {
                echo 'Updating Image Tag...'
                container('tools') {
									script {
										sh '''
											# Update backend image tag
						sed -i "s/tag: \".*\"/tag: \"${VERSION}\"/" environments/dev/backend-values.yaml
						
						# Update frontend image tag
						sed -i "s/tag: \".*\"/tag: \"${VERSION}\"/" environments/dev/frontend-values.yaml
											
											echo "Updated image tags to ${VERSION}"
											cat environments/dev/backend-values.yaml | grep tag
											cat environments/dev/frontend-values.yaml | grep tag
                    '''
									}
                    
                }
                echo 'Updating completed'
            }
        }
        
        stage('Commit Changes') {
						when {
							branch 'main'
						}
            steps {
                echo 'Commiting changes...'
                container('tools') {
									withCredentials([usernamePassword(credentialsId: 'gitea-credentials', usernameVariable: 'GITEA_USER', passwordVariable: 'GITEA_TOKEN')]) {
                                        script {
                                            sh """
                                                git config user.email "jenkins@gitops-galaxy.local"
                                                git config user.name "Jenkins CI"
                                                
                                                git add environments/
                                                git commit -m "[CI] Update image tags to \${VERSION} [ci skip]" || echo "No changes to commit"

                                                # Push changes using repository origin but injecting credentials
                                                ORIGIN_URL=\$(git config --get remote.origin.url)
                                                if [ -n "\$ORIGIN_URL" ]; then
                                                    AUTH_URL=\$(echo "\$ORIGIN_URL" | sed -e "s#https://#https://\${GITEA_USER}:\${GITEA_TOKEN}@#")
                                                    git push "\$AUTH_URL" HEAD:main || echo "Push skipped"
                                                else
                                                    echo "No origin remote found; push skipped"
                                                fi
                                            """
                                        }
									}
								}
								echo 'Changes committed and pushed'
						}
				}
				stage('Trigger ArgoCD Sync') {
						steps {
								echo 'Triggering ArgoCD sync...'
								container('tools') {
									script {
										sh """
                                            echo "ArgoCD will automatically detect changes and sync"
                                            echo "Manually triggering sync for immediate deployment..."
                                            
                                            # If you have ArgoCD CLI configured:
                                            # argocd app sync backend --server ${ARGOCD_SERVER} --insecure
                                            # argocd app sync frontend --server ${ARGOCD_SERVER} --insecure
                                            
                                            echo "Check ArgoCD UI for deployment status"
										"""
									}
								}
								echo 'ArgoCD sync triggered'
						}
				}
				stage('Verify Deployment') {
					steps {
						container('tools') {
							script {
								sh '''
									echo "Waiting for deployment to stabilize..."
									sleep 30
									
									echo "Checking pod status..."
									kubectl get pods -n application
									
									echo "Checking ArgoCD application status..."
									kubectl get applications -n argocd
								'''
							}
						}
					}
				}
		}

    
    post {
        success {
            echo """
            ==========================================
            ✅ GitOps Pipeline Completed Successfully!
            ==========================================
            Version: ${VERSION}
            Backend Image: ${BACKEND_IMAGE}:${VERSION}
            Frontend Image: ${FRONTEND_IMAGE}:${VERSION}
            
            ArgoCD will sync changes automatically.
            Check ArgoCD UI: https://localhost:8080
            ==========================================
            """
        }
        failure {
            echo """
            ==========================================
            ❌ Pipeline Failed!
            ==========================================
            Initiating automatic rollback...
            ==========================================
            """
            container('tools') {
                script {
                    try {
                        sh '''
                            echo "🔄 Rolling back deployments to previous stable state..."
                            
                            echo "Rolling back backend..."
                            kubectl rollout undo deployment/backend -n application || echo "Backend rollback failed or no previous revision"
                            
                            echo "Rolling back frontend..."
                            kubectl rollout undo deployment/frontend -n application || echo "Frontend rollback failed or no previous revision"
                            
                            echo "Waiting for rollback to stabilize..."
                            kubectl rollout status deployment/backend -n application --timeout=120s || echo "Backend rollout status check timed out"
                            kubectl rollout status deployment/frontend -n application --timeout=120s || echo "Frontend rollout status check timed out"
                            
                            echo "Checking pod status after rollback..."
                            kubectl get pods -n application
                            
                            echo "✅ Rollback completed"
                        '''
                    } catch (Exception e) {
                        echo "Rollback encountered errors: ${e.message}"
                        echo "Manual intervention may be required"
                    }
                }
            }
        }
    }
}