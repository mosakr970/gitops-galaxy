{{/*
Expand the name of the chart.
*/}}
{{- define "ci-cd.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "ci-cd.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "ci-cd.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "ci-cd.labels" -}}
helm.sh/chart: {{ include "ci-cd.chart" . }}
{{ include "ci-cd.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: gitops-galaxy
{{- end }}

{{/*
Selector labels
*/}}
{{- define "ci-cd.selectorLabels" -}}
app.kubernetes.io/name: {{ include "ci-cd.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Jenkins labels
*/}}
{{- define "ci-cd.jenkins.labels" -}}
{{ include "ci-cd.labels" . }}
app: jenkins
{{- end }}

{{/*
Registry labels
*/}}
{{- define "ci-cd.registry.labels" -}}
{{ include "ci-cd.labels" . }}
app: docker-registry
{{- end }}
