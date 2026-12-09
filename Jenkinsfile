
pipeline {
    agent none

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        string(
            name: 'APP_REPOSITORY_URL',
            defaultValue: 'https://github.com/pillalokesh/entrepreneur-platform.git',
            description: 'Application GitHub repository HTTPS URL'
        )

        choice(
            name: 'APP_BRANCH',
            choices: ['main', 'feature/ai-agent'],
            description: 'Select application branch'
        )

        string(
            name: 'APP_GIT_CREDENTIAL_ID',
            defaultValue: '',
            description: 'Optional Jenkins credential ID if app repository is private'
        )

        string(
            name: 'BUILD_AGENT_LABEL',
            defaultValue: '',
            description: 'Exact label of existing build agent'
        )

        string(
            name: 'DEPLOY_AGENT_LABEL',
            defaultValue: '',
            description: 'Exact label of existing deploy agent'
        )
    }

    environment {
        PAGES_PROJECT = 'entrepreneur-platform'
    }

    stages {

        // --------------------------------------------------
        // 1. VALIDATE CONFIGURATION
        // --------------------------------------------------

        stage('Validate Configuration') {
            agent any

            steps {
                script {
                    if (!params.APP_REPOSITORY_URL?.trim()) {
                        error('APP_REPOSITORY_URL is required.')
                    }

                    if (!(params.APP_BRANCH in ['main', 'feature/ai-agent'])) {
                        error('Unsupported application branch.')
                    }

                    if (!params.BUILD_AGENT_LABEL?.trim()) {
                        error('BUILD_AGENT_LABEL is required.')
                    }

                    if (
                        params.APP_BRANCH == 'main' &&
                        !params.DEPLOY_AGENT_LABEL?.trim()
                    ) {
                        error('DEPLOY_AGENT_LABEL is required for main branch.')
                    }
                }

                echo "Selected application branch: ${params.APP_BRANCH}"
                echo 'Pipeline configuration validated.'
            }
        }

        // --------------------------------------------------
        // 2. MAIN BRANCH - FRONTEND BUILD
        // --------------------------------------------------

        stage('Build and Verify Application') {

            when {
                beforeAgent true
                expression {
                    params.APP_BRANCH == 'main'
                }
            }

            agent {
                label "${params.BUILD_AGENT_LABEL ?: 'NO_VERIFIED_BUILD_AGENT_LABEL'}"
            }

            steps {
                deleteDir()

                dir('application') {

                    script {
                        if (params.APP_GIT_CREDENTIAL_ID?.trim()) {
                            git branch: params.APP_BRANCH,
                                credentialsId: params.APP_GIT_CREDENTIAL_ID.trim(),
                                url: params.APP_REPOSITORY_URL
                        } else {
                            git branch: params.APP_BRANCH,
                                url: params.APP_REPOSITORY_URL
                        }
                    }

                    dir('frontend/public-website') {

                        echo 'Building Public Website'

                        sh 'node --version'
                        sh 'npm --version'

                        sh 'npm install'

                        sh '''
                            set -eu

                            if node -e "process.exit(require('./package.json').scripts?.test ? 0 : 1)"; then
                                npm test
                            else
                                echo 'No test script found. Skipping tests.'
                            fi
                        '''

                        withEnv([
                            'VITE_API_BASE_URL=https://entrepreneur-platform-production.up.railway.app/api',
                            'CUSTOMER_APP_URL=https://entrepreneur-platform.pages.dev/customer',
                            'ENTREPRENEUR_APP_URL=https://entrepreneur-platform.pages.dev/entrepreneur'
                        ]) {
                            sh 'npm run build:production'
                        }

                        sh '''
                            set -eu

                            test -d dist

                            test -f dist/customer/index.html
                            test -f dist/customer/config.js
                            test -f dist/entrepreneur/index.html
                            test -f dist/entrepreneur/config.js

                            find dist -type f -print -quit | grep -q .

                            echo 'Public website build verification successful.'
                        '''

                        stash(
                            name: 'frontend-dist',
                            includes: 'dist/**',
                            useDefaultExcludes: false
                        )
                    }
                }
            }
        }

        // --------------------------------------------------
        // 3. FEATURE/AI-AGENT BRANCH - AI TESTING
        // --------------------------------------------------

        stage('Build and Test AI Agent') {

            when {
                beforeAgent true
                expression {
                    params.APP_BRANCH == 'feature/ai-agent'
                }
            }

            agent {
                label "${params.BUILD_AGENT_LABEL ?: 'NO_VERIFIED_BUILD_AGENT_LABEL'}"
            }

            steps {
                deleteDir()

                dir('application') {

                    script {
                        if (params.APP_GIT_CREDENTIAL_ID?.trim()) {
                            git branch: params.APP_BRANCH,
                                credentialsId: params.APP_GIT_CREDENTIAL_ID.trim(),
                                url: params.APP_REPOSITORY_URL
                        } else {
                            git branch: params.APP_BRANCH,
                                url: params.APP_REPOSITORY_URL
                        }
                    }

                    dir('ai-agent') {

                        echo 'Building and Testing AI Agent'

                        sh 'node --version'
                        sh 'npm --version'

                        sh '''
                            set -eu

                            test -f package.json

                            echo 'Running AI Agent test suite.'

                            npm test

                            echo 'AI Agent tests completed successfully.'
                        '''
                    }
                }
            }
        }

        // --------------------------------------------------
        // 4. MAIN BRANCH - CLOUDFLARE DEPLOYMENT
        // --------------------------------------------------

        stage('Deploy to Cloudflare Pages') {

            when {
                beforeAgent true
                expression {
                    params.APP_BRANCH == 'main'
                }
            }

            agent {
                label "${params.DEPLOY_AGENT_LABEL ?: 'NO_VERIFIED_DEPLOY_AGENT_LABEL'}"
            }

            steps {
                deleteDir()

                unstash 'frontend-dist'

                withCredentials([
                    string(
                        credentialsId: 'cloudflare-pages-api-token',
                        variable: 'CLOUDFLARE_API_TOKEN'
                    ),
                    string(
                        credentialsId: 'cloudflare-account-id',
                        variable: 'CLOUDFLARE_ACCOUNT_ID'
                    )
                ]) {

                    sh '''
                        set -eu

                        test -n "$CLOUDFLARE_API_TOKEN"
                        test -n "$CLOUDFLARE_ACCOUNT_ID"

                        wrangler --version

                        wrangler pages deploy dist \
                            --project-name "$PAGES_PROJECT" \
                            --branch "$APP_BRANCH"

                        echo "Cloudflare Pages deployment command completed."
                    '''
                }
            }
        }
    }

    // --------------------------------------------------
    // 5. POST BUILD STATUS
    // --------------------------------------------------

    post {

        success {
            script {
                if (params.APP_BRANCH == 'main') {
                    echo 'Main branch frontend build and deployment completed successfully.'
                    echo 'Website: https://entrepreneur-platform.pages.dev'
                } else if (params.APP_BRANCH == 'feature/ai-agent') {
                    echo 'AI Agent branch tests completed successfully.'
                    echo 'AI Agent deployment is not enabled yet.'
                }
            }
        }

        failure {
            echo 'Pipeline failed. Check the Jenkins Console Output.'
        }

        always {
            echo "Selected branch: ${params.APP_BRANCH}"
            echo 'Pipeline execution finished.'
        }
    }
}
