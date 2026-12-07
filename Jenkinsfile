pipeline {
  agent none

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  parameters {
    string(name: 'APP_REPOSITORY_URL', defaultValue: '', description: 'Required HTTPS clone URL of the separate entrepreneur-platform GitHub repository')
    string(name: 'APP_BRANCH', defaultValue: 'main', description: 'Application branch to build and deploy')
    string(name: 'APP_GIT_CREDENTIAL_ID', defaultValue: '', description: 'Optional Jenkins Git username/password credential ID for a private app repository')
    string(name: 'BUILD_AGENT_LABEL', defaultValue: '', description: 'Required exact label of the existing Jenkins build agent')
    string(name: 'DEPLOY_AGENT_LABEL', defaultValue: '', description: 'Required exact label of the existing Jenkins deployment agent')
  }

  environment {
    PAGES_PROJECT = 'entrepreneur-platform'
  }

  stages {
    stage('Build and verify application') {
      agent { label "${params.BUILD_AGENT_LABEL ?: 'NO_VERIFIED_BUILD_AGENT_LABEL'}" }
      steps {
        script {
          if (!params.APP_REPOSITORY_URL?.trim()) {
            error('Set APP_REPOSITORY_URL to the HTTPS clone URL of the separate entrepreneur-platform repository.')
          }
          if (!params.APP_BRANCH?.trim()) {
            error('APP_BRANCH must be set.')
          }
          if (!params.BUILD_AGENT_LABEL?.trim()) {
            error('Set BUILD_AGENT_LABEL to the verified label of the existing build agent.')
          }
          if (!params.DEPLOY_AGENT_LABEL?.trim()) {
            error('Set DEPLOY_AGENT_LABEL to the verified label of the existing deployment agent.')
          }
        }
        deleteDir()
        dir('application') {
          if (params.APP_GIT_CREDENTIAL_ID?.trim()) {
            git branch: params.APP_BRANCH, credentialsId: params.APP_GIT_CREDENTIAL_ID.trim(), url: params.APP_REPOSITORY_URL
          } else {
            git branch: params.APP_BRANCH, url: params.APP_REPOSITORY_URL
          }
          sh 'npm ci'
          sh '''
            set -eu
            if node -e "process.exit(require('./package.json').scripts?.test ? 0 : 1)"; then
              npm test
            else
              echo 'No test script is defined in package.json; skipping tests.'
            fi
          '''
          sh 'npm run build'
          sh '''
            set -eu
            test -d dist
            find dist -type f -print -quit | grep -q .
          '''
          stash name: 'frontend-dist', includes: 'dist/**', useDefaultExcludes: false
        }
      }
    }

    stage('Deploy Cloudflare Pages') {
      agent { label "${params.DEPLOY_AGENT_LABEL ?: 'NO_VERIFIED_DEPLOY_AGENT_LABEL'}" }
      steps {
        unstash 'frontend-dist'
        withCredentials([
          string(credentialsId: 'cloudflare-pages-api-token', variable: 'CLOUDFLARE_API_TOKEN'),
          string(credentialsId: 'cloudflare-account-id', variable: 'CLOUDFLARE_ACCOUNT_ID')
        ]) {
          sh '''
            set -eu
            test -n "$CLOUDFLARE_API_TOKEN"
            test -n "$CLOUDFLARE_ACCOUNT_ID"
            wrangler pages deploy dist \\
              --project-name "$PAGES_PROJECT" \\
              --branch "$APP_BRANCH"
            echo "Deployed website: https://$PAGES_PROJECT.pages.dev"
          '''
        }
      }
    }
  }

  post {
    always {
      echo 'Pipeline finished.'
    }
  }
}
